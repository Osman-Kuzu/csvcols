use strict;
use warnings;
use Test::More;
use File::Temp qw(tempfile);
use File::Spec;

my $script = File::Spec->catfile('.', 'csvcols.pl');

sub read_file {
    my ($path) = @_;
    open my $fh, '<:raw', $path or die "cannot read $path: $!";
    local $/;
    my $contents = <$fh> // '';
    close $fh;
    return $contents;
}

sub run_csvcols {
    my ($contents) = @_;
    my ($input_fh, $input_path) = tempfile();
    binmode $input_fh;
    print {$input_fh} $contents;
    close $input_fh;

    my ($out_fh, $out_path) = tempfile();
    close $out_fh;
    my ($err_fh, $err_path) = tempfile();
    close $err_fh;

    my $status = system(qq{$^X "$script" "$input_path" > "$out_path" 2> "$err_path"});
    my $exit = $status == -1 ? -1 : $status >> 8;
    my $stdout = read_file($out_path);
    my $stderr = read_file($err_path);

    unlink $input_path, $out_path, $err_path;
    return ($exit, $stdout, $stderr);
}

subtest 'matching rows pass silently' => sub {
    my ($exit, $stdout, $stderr) = run_csvcols("name,note\nAda,hello\n");
    is($exit, 0, 'exits successfully');
    is($stdout, '', 'prints nothing');
    is($stderr, '', 'writes no error');
};

subtest 'short row reports its physical line number' => sub {
    my ($exit, $stdout) = run_csvcols("name,note,city\nAda,hello,London\nBob,Paris\n");
    is($exit, 1, 'exits with mismatch status');
    is($stdout, "row 3: expected 3 got 2\n", 'reports the mismatching row');
};

subtest 'quoted comma counts as one field' => sub {
    my ($exit, $stdout) = run_csvcols("name,note,city\nAda,\"hello, friend\",London\n");
    is($exit, 0, 'quoted comma does not create a mismatch');
    is($stdout, '', 'prints nothing for a matching file');
};

subtest 'CRLF rows are handled' => sub {
    my ($exit, $stdout) = run_csvcols("name,note\r\nAda,hello\r\nBob\r\n");
    is($exit, 1, 'detects mismatch in CRLF file');
    is($stdout, "row 3: expected 2 got 1\n", 'reports correct line and count');
};

done_testing();
