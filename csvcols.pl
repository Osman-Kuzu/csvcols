use strict;
use warnings;

binmode STDOUT, ':raw';
@ARGV == 1 or die "Usage: perl csvcols.pl <file.csv>\n";
my $path = $ARGV[0];
open my $fh, '<:raw', $path or die "Usage: perl csvcols.pl <file.csv>\n";

my @lines = <$fh>;
close $fh or die "cannot close $path: $!\n";

for my $line (@lines) {
    $line =~ s/\r?\n\z//;
}
pop @lines if @lines && $lines[-1] eq '';
exit 0 unless @lines;

sub column_count {
    my ($line) = @_;
    my $count = 1;
    my $quoted = 0;
    my @chars = split //, $line;

    for (my $i = 0; $i < @chars; $i++) {
        if ($chars[$i] eq '"') {
            if ($quoted && $i + 1 < @chars && $chars[$i + 1] eq '"') {
                $i++;
            } else {
                $quoted = !$quoted;
            }
        } elsif ($chars[$i] eq ',' && !$quoted) {
            $count++;
        }
    }

    return $count;
}

my $expected = column_count(shift @lines);
my $has_mismatch = 0;
my $row_number = 1;

for my $line (@lines) {
    $row_number++;
    my $got = column_count($line);
    if ($got != $expected) {
        print "row $row_number: expected $expected got $got\n";
        $has_mismatch = 1;
    }
}

exit($has_mismatch ? 1 : 0);
