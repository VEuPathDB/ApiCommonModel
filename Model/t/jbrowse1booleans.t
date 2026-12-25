use strict;
use warnings;
use Test::More;
use JSON;
use lib $ENV{GUS_HOME} . "/lib/perl";

# JBrowse 1 reads boolean options for truthiness, so a quoted "false" (or "JSON::false")
# turns an option ON with no error anywhere. Booleans must be emitted as JSON::true/false.
my $NS = 'ApiCommonModel::Model::JBrowseTrackConfig';
my @CLASSES = qw(ReferenceSequenceTrackConfig ProteinRefSeqTrackConfig AnnotatedGenomeTrackConfig
                 LongReadRNASeqTrackConfig ApolloGffTrackConfig SignalPeptideTrackConfig SmallNcRnaSeq);

my %ARGS = (application_type => 'jbrowse', project_name => 'PlasmoDB', build_number => 72,
            organism_abbrev => 'pfal3D7', dataset_name => 'pfal3D7_x_RSRC', summary => 'summary',
            relative_path_to_file => 'Pfalciparum3D7/x.gff.gz', url => '/a/x', key => 'Key', label => 'label',
            type => 'transcript', glyph => 'JBrowse/View/FeatureGlyph/Box', query_params => {});

sub stringBooleans {
  my ($data, $path) = @_;
  if (ref $data eq 'HASH') {
    return map { stringBooleans($data->{$_}, "$path.$_") } sort keys %$data;
  }
  if (ref $data eq 'ARRAY') {
    return map { stringBooleans($data->[$_], "$path\[$_\]") } 0 .. $#$data;
  }
  return (!ref $data && defined $data && $data =~ /^(?:JSON::(?:PP::)?)?(?:true|false)$/) ? ("$path=$data") : ();
}

foreach my $class (@CLASSES) {
  eval "require ${NS}::$class; 1" or die $@;
  my $served = decode_json(encode_json("${NS}::$class"->new({%ARGS})->getConfigurationObject()));
  is_deeply([stringBooleans($served, $class)], [], "$class: no booleans emitted as strings");
}

done_testing();
