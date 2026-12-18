package ApiCommonModel::Model::JBrowseTrackConfig::ProteinExpressionMassSpec;
use base qw(ApiCommonModel::Model::JBrowseTrackConfig::Segments);
use strict;
use warnings;

use ApiCommonModel::Model::JBrowseTrackConfig::GFFStore;

sub getGlyph {$_[0]->{glyph} }
sub setGlyph {$_[0]->{glyph} = $_[1]}

sub new {
	my ($class, $args) = @_;
	my $self = $class->SUPER::new($args);

	my $datasetConfig = $self->getDatasetConfigObj();
	$datasetConfig->setCategory("Proteomics");
	$datasetConfig->setSubcategory("Protein Expression");

	$self->setId($args->{key});
	$self->setLabel($args->{label});
	$self->setGlyph($args->{glyph});

	$self->setStore(ApiCommonModel::Model::JBrowseTrackConfig::GFFStore->new($args));

	# Genome alignments split a peptide into one 'align' row per exon under its
	# ms_peptide parent; protein alignments are single rows with no gap to draw.
	if($self->getSequenceType() eq 'genome') {
		$self->setGlyph("JBrowse/View/FeatureGlyph/Segments") unless(defined $self->getGlyph());
		$self->setSubParts("align");
	}
	else {
		$self->setGlyph("JBrowse/View/FeatureGlyph/Box") unless(defined $self->getGlyph());
	}

	my $detailsFunction = "{massSpecDetails}";
	$self->setOnClickContent($detailsFunction);
	$self->setViewDetailsContent($detailsFunction);
	$self->setDisplayMode("compact");
	$self->setBorderColor("black");

	return $self;
}


sub getJBrowseStyle {
	my $self = shift;

	my $jbrowseStyle = $self->SUPER::getJBrowseStyle();

	# 'massSpecColor' function does NOT work as we are not running SQL
	# $jbrowseStyle->{color} = "{massSpecColor}";
	$jbrowseStyle->{label} = "Sample,sample,name";
	return $jbrowseStyle;
}


1;
