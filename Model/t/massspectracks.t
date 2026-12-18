use strict;
use warnings;
use Test::More;
use lib $ENV{GUS_HOME} . "/lib/perl";
use ApiCommonModel::Model::JBrowseTrackConfig::ProteinExpressionMassSpec;
use ApiCommonModel::Model::JBrowseTrackConfig::UnifiedMassSpecTrackConfig;

my $NS = 'ApiCommonModel::Model::JBrowseTrackConfig';

# Genome-aligned peptide GFFs are ms_peptide parents with one 'align' child per
# genomic segment, so a junction-spanning peptide must draw as joined segments.
# Protein-aligned GFFs are single ms_peptide rows: there is no gap to draw.
sub jbrowse1 {
  my ($class, %args) = @_;
  return "${NS}::$class"->new({application_type => 'jbrowse', project_name => 'PlasmoDB', build_number => 72,
                               relative_path_to_file => 'P/x.gff.gz', organism_abbrev => 'pfal3D7',
                               key => "$class key", label => "$class label", %args})->getConfigurationObject();
}

foreach my $class (qw(ProteinExpressionMassSpec UnifiedMassSpecTrackConfig)) {
  my $genome = jbrowse1($class);
  is($genome->{glyph}, 'JBrowse/View/FeatureGlyph/Segments', "$class genome: Segments glyph");
  is($genome->{subParts}, 'align', "$class genome: subParts are the align rows");
}

my $protein = jbrowse1('ProteinExpressionMassSpec', sequence_type => 'protein');
is($protein->{glyph}, 'JBrowse/View/FeatureGlyph/Box', 'protein: Box glyph');
ok(!exists $protein->{subParts}, 'protein: no subParts');

is(jbrowse1('UnifiedMassSpecTrackConfig')->{label}, 'UnifiedMassSpecPeptides', 'unified keeps its label');

done_testing();
