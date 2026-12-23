use strict;
use warnings;
use Test::More;
use JSON;
use lib $ENV{GUS_HOME} . "/lib/perl";
use ApiCommonModel::Model::JBrowseTrackConfig::ProteinRefSeqTrackConfig;

# JBrowse 1's Sequence track tests these options for truthiness, so they must reach
# the browser as JSON booleans: the string "false" draws the DNA-only rows.
my $track = ApiCommonModel::Model::JBrowseTrackConfig::ProteinRefSeqTrackConfig->new({
  application_type => 'jbrowse', project_name => 'PlasmoDB', build_number => 72,
  relative_path_to_file => '/a/service/jbrowse/store?data=P/AnnotatedProteins.fasta',
  organism_abbrev => 'pfal3D7', sequence_type => 'protein',
  key => 'Reference Sequence', label => 'refseq',
})->getConfigurationObject();

my $served = decode_json(encode_json($track));

is($served->{seqType}, 'protein', 'seqType is protein');
foreach my $option (qw(showReverseStrand showTranslation)) {
  ok(JSON::is_bool($served->{$option}), "$option is a JSON boolean");
  ok(!$served->{$option}, "$option is false");
}

done_testing();
