package ApiCommonModel::Model::JBrowseTrackConfig::UnifiedMassSpecTrackConfig;
use base qw(ApiCommonModel::Model::JBrowseTrackConfig::ProteinExpressionMassSpec);
use strict;
use warnings;

use JSON;

sub new {
    my ($class, $args) = @_;
    my $self = $class->SUPER::new($args);

    $self->setColor("{massSpecColor}");
    # massSpecColor reads a feature 'color' these GFFs never carry, so JBrowse 1 always drew its fallback.
    $self->setJBrowse2Color('gray');

    $self->setId("All MS/MS Peptides");
    $self->setLabel("UnifiedMassSpecPeptides");

    $self->setMaxFeatureScreenDensity(0.5);
    $self->setRegionFeatureDensities(JSON::true);

    return $self;
}

1;
