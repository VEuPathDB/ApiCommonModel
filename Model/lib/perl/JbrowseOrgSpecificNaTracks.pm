package ApiCommonModel::Model::JbrowseOrgSpecificNaTracks;

use strict;
use lib $ENV{GUS_HOME} . "/lib/perl";

use JSON;
use ApiCommonModel::Model::JBrowseTrackConfig::ReferenceSequenceTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::UnifiedMassSpecTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::ScaffoldsTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::CentromereTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::TrnaTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::NrdbProteinTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::VCFStore;
use ApiCommonModel::Model::JBrowseTrackConfig::AlignmentsTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::ChipChipSmoothedTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::BigWigStore;
use ApiCommonModel::Model::JBrowseTrackConfig::ChipChipPeakTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::CnvArrayTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::ProteinExpressionMassSpec;
use ApiCommonModel::Model::JBrowseTrackConfig::SmallNcRnaSeq;
use ApiCommonModel::Model::JBrowseTrackConfig::ApolloGffTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::VcfTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::VariantTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::SyntenyTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::LongReadRNASeqTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::AntiSmashTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::LowComplexityTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::TransposableElements;
use ApiCommonModel::Model::JBrowseTrackConfig::MicrosatelliteStsTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::HaplotypeBlockTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::BindingSitesTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::RepeatsTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::EstTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::OrfTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::ClonedInsertEndsTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::AuxiliaryGffTrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::TrackConfig;
use ApiCommonModel::Model::JBrowseTrackConfig::GFFStore;
use ApiCommonModel::Model::JBrowseTrackConfig::MultiBigWigTrackConfig;

use Data::Dumper;

use URI::Escape;
use Storable 'dclone';
use Tie::IxHash;

sub processOrganism {
  my ($organismAbbrev, $projectName, $isApollo, $buildNumber, $webservicesDir, $applicationType, $jbrowseUtil, $result) = @_;

  my %datasets;
  my $t = tie %datasets, 'Tie::IxHash';
  my %strain;

  my $datasetProps = $jbrowseUtil->getDatasetProperties();

  my $dbh = $jbrowseUtil->getDbh();

  ### Get organism properties
  my $orgHash = ($datasetProps->{'organism'});
  my $nameForFileNames = ($orgHash->{organismNameForFiles});
  my $projectName = ($orgHash->{projectName});
  my $isAnnotated = ($orgHash->{isAnnotatedGenome});
  my $isReference = ($orgHash->{isReferenceStrain});

  &addReferenceSequence($applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addScaffolds($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addCentromere($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addTransposableElements($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addMicrosatelliteSts($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addHaplotypeBlock($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addFeatureBindingSite($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addUnifiedMassSpec($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev);
  &addMergedShortVariants($applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $webservicesDir, $organismAbbrev);

  #  &addSynteny($applicationType, $dbh, $result);

  &addDatasets($dbh, \%datasets, \%strain, $projectName) unless($isApollo);

  # TODO: get these from buildProps
  my $datasetProperties = $datasetProps;

  &addSynteny($applicationType, $dbh, $result, $organismAbbrev, $projectName);

  &addChipChipTracks($result, $datasetProperties, $webservicesDir, $projectName, $buildNumber,$nameForFileNames, $applicationType, $organismAbbrev);
  &addSmallNcRnaSeq($datasetProperties, $projectName, $buildNumber, $nameForFileNames, $applicationType, $result, $organismAbbrev);

  &addLowComplexity($result, $datasetProps, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev);

  &addTandemRepeats($result, $datasetProps, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev);
  &addRepeatMaskerRepeats($result, $datasetProps, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev);

  &addESTs($result, $datasetProps, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev);

  &addOrfs($result, $datasetProps, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev);

  &addClonedInsertEnds($result, $datasetProps, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev);

  &addAuxiliaryUtrAnnotations($result, $nameForFileNames, $projectName, $buildNumber, $applicationType, $organismAbbrev);

  &addProteinExpressionMassSpec($result, $datasetProperties, $nameForFileNames, $organismAbbrev, $projectName, $buildNumber, $applicationType, $webservicesDir);
  &addVCF($dbh, $result, $datasetProperties, $nameForFileNames, $organismAbbrev, $projectName, $buildNumber, $applicationType);
  #&addGFF($dbh, $result, $datasetProperties);

  if ($projectName !~ m/HostDB/ && $organismAbbrev !~ m/cgloCBS148.51/ && $organismAbbrev !~ m/pgig/ && $organismAbbrev !~ m/amutUAMH3576/ && $organismAbbrev !~ m/anigUAMH3544/ && $organismAbbrev !~ m/bcerUAMH5669/){
      &addNrdbProteinAlignments($result, $datasetProperties, $nameForFileNames, $organismAbbrev, $projectName, $buildNumber, $applicationType, $datasetProperties, $webservicesDir);
  }

  if ($organismAbbrev !~ m/dmeliso-1/ ){
      &addApolloGFF($dbh, $result, $organismAbbrev, $applicationType);
  }

  &addMergedRnaSeq($result, $datasetProperties, $projectName, $nameForFileNames, $organismAbbrev, $buildNumber, $applicationType);

  &addLongReadRNASeq($result, $datasetProperties, $nameForFileNames, $webservicesDir, $projectName, $buildNumber, $applicationType, $organismAbbrev);


  # TODO:  need to set isReference 
  if($projectName eq 'FungiDB' && $isReference) {
      &addAntismash($result, $nameForFileNames, $webservicesDir, $projectName, $applicationType, $buildNumber, $organismAbbrev);
  }


  # other organism specific tracks
  if($organismAbbrev eq 'tcruCLBrenerEsmeraldo-like') {
      &addCnvArray($result, $projectName, $applicationType, $webservicesDir, $nameForFileNames, $buildNumber, $organismAbbrev);
  }
  # TODO: Add back
  #if ($isAnnotated eq 'true'){
  #    &addAnnotatedGenome($dbh, $result, $datasetProperties);
  #}
  #&addFastaAssemblyTrack($dbh, $result, $datasetProperties);

  unless($isApollo) {
      $result->{datasets} = \%datasets;
      $result->{dataset_id} = $organismAbbrev;

      # $organismAbbrev is internal_abbrev here; if not same as public_abbrev
      # then the dataset_id needs be set to public_abbrev
      if ($strain{$organismAbbrev}->{public} ne $organismAbbrev) {
	  $result->{dataset_id} = $strain{$organismAbbrev}->{public};
      }
  }

  my $orgPublicAbbrev = $strain{$organismAbbrev}->{public};
  if ($isAnnotated eq 'true' && $applicationType eq 'jbrowse2') {
    &addJBrowse2GeneModels($result, $organismAbbrev, $projectName, $buildNumber, $nameForFileNames);
  }
  elsif ($isAnnotated eq 'true'){
    &addGenes($result, $orgPublicAbbrev, $projectName, $nameForFileNames);
    &addGeneDensity($result, $orgPublicAbbrev, $projectName, $nameForFileNames);
  }
}

sub addDatasets {
  my ($dbh, $datasets, $strain, $projectName) = @_;
  #Public facing track requires public_abbrev here!
  my $sql = "select public_abbrev, internal_abbrev, organism_name FROM Apidbtuning.organismattributes where project_id = '$projectName' order by organism_name";

  my $sh = $dbh->prepare($sql);
  $sh->execute();

  while(my ($abbrev, $internalAbbrev, $name) = $sh->fetchrow_array()) {
    $datasets->{$abbrev}->{name} = $name;
    $datasets->{$abbrev}->{url} = "?data=/a/service/jbrowse/tracks/${abbrev}";
    $strain->{$internalAbbrev}->{public} = $abbrev;
  }
  $sh->finish();
}


sub addVCF {
  my ($dbh, $result, $datasetProperties, $nameForFileNames, $organismAbbrev, $projectName, $buildNumber, $applicationType) = @_;

  my $vcfDatasets = $datasetProperties->{vcffile} ? $datasetProperties->{vcffile} : {};

  foreach my $dataset (sort keys %$vcfDatasets) {
    next unless($dataset =~ /VCF/);
    my $experimentName = $dataset =~ m/${organismAbbrev}_(.+)_ebi_VCF_RSRC/;
    my $datasetDisplayName = $vcfDatasets->{$dataset}->{datasetDisplayName};
    my $summary = $vcfDatasets->{$dataset}->{summary};
    
    $summary =~ s/\n/ /g;
    my $shortAttribution = $datasetProperties->{$dataset}->{shortAttribution};

      my $sampleName = $vcfDatasets->{$dataset}->{datasetName};
      my ($vcfFileName) = $sampleName =~ m/${organismAbbrev}_(.+)_ebi_VCF_RSRC/;
      my $keyName = $vcfFileName;
 	  $keyName =~ s/_/ /g;
	  $keyName =~ s/\./ /g;
      #my $vcfUrl = "/a/service/jbrowse/store?data=" . uri_escape_utf8("${nameForFileNames}/vcf/${sampleName}/${vcfFileName}.vcf.gz");
      my $relativePathToVcfFile = "${nameForFileNames}/prealigned/vcf/${sampleName}/${vcfFileName}.vcf.gz";
      my $alignment = ApiCommonModel::Model::JBrowseTrackConfig::VcfTrackConfig->new({
												project_name => $projectName,
                                                                                                build_number => $buildNumber,
                                                                                                relative_path_to_file => $relativePathToVcfFile,
												dataset_name  => $dataset,
												study_display_name => $datasetDisplayName,
												description => $summary,
                                                                                                key => "$keyName SNPs from VCF",
                                                                                                label => "${sampleName} SNPs",
                                                                                                application_type => $applicationType,
                                                                                                organism_abbrev => $organismAbbrev,
                                                                                                attribution => $shortAttribution,
                                                                                                summary => $summary,
                                                                                              })->getConfigurationObject();

      push @{$result->{tracks}}, $alignment;
  }
}

sub addApolloGFF {
    my ($dbh, $result, $organismAbbrev, $applicationType) = @_;

  my $sql = "select count(*) from apidbtuning.ApolloId aid, apidbtuning.organismattributes oa where (oa.public_abbrev='".$organismAbbrev."' OR oa.internal_abbrev='".$organismAbbrev."') and aid.organism = oa.organism_name";

  my $sh = $dbh->prepare($sql);
  $sh->execute();
  my $count = $sh->fetchrow_array();
  $sh->finish();
  if($count > 0) {

    my $apolloDescription = "Community annotation represents user provided effort to improve the current gene models and offer alternatives based on -omic level evidence. Users can utilise our Apollo instance for creating and editing functional annotation to be displayed in this track. Only when the status of the gene model is changed to 'Finished' will the model be displayed, normally within 24 hours of the status change.";

    my $track = ApiCommonModel::Model::JBrowseTrackConfig::ApolloGffTrackConfig->new({
                                                                                                application_type => $applicationType,
                                                                                                organism_abbrev => $organismAbbrev,
												summary => $apolloDescription,
                                                                                              })->getConfigurationObject();
    push @{$result->{tracks}}, $track if($track);
  }
}

sub addMergedRnaSeq {
  my ($result, $datasetProperties, $projectName, $nameForFileNames, $organismAbbrev, $buildNumber, $applicationType) = @_;
  my @urlArray;
  my @multiUrls;
  my $genomeName = $nameForFileNames;

  my $bigwigBaseDir = "/var/www/Common/apiSiteFilesMirror/webServices/${projectName}/build-${buildNumber}/${nameForFileNames}/bulkrnaseq/bigwig";

  # Only include datasets that are actually registered/public (present in
  # datasetAndPresenterProps.conf, i.e. $datasetProperties->{rnaseq}) -- a
  # directory existing under bulkrnaseq/bigwig does not by itself mean the
  # dataset is meant to be user-visible; some are deliberately internal-only
  # or superseded (see ToxoDB.xml's commented-out/internalDataset entries).
  my $rnaSeqDatasets = $datasetProperties->{rnaseq} ? $datasetProperties->{rnaseq} : {};
  my @datasets = grep { -d "${bigwigBaseDir}/$_" } sort keys %$rnaSeqDatasets;

  foreach my $dataset (@datasets) {
    my $bigWigRelativePath = "${bigwigBaseDir}/${dataset}/mergedBigwigs/*";
    my @bigwigFiles = glob($bigWigRelativePath);
    foreach (@bigwigFiles) {
      my $bigwigName = (split '/', $_)[-1];
      my $shortBigwigName = "${dataset}_" . substr($bigwigName, 0, -3);
      my $bigwigUrl = "/a/service/jbrowse/store?data=" . uri_escape_utf8("${nameForFileNames}/bulkrnaseq/bigwig/${dataset}/mergedBigwigs/${bigwigName}");
      push @urlArray, { url => $bigwigUrl, name => $shortBigwigName, color => 'black' };
      push @multiUrls, { relative_path_to_file => "${nameForFileNames}/bulkrnaseq/bigwig/${dataset}/mergedBigwigs/${bigwigName}",
                         name => $shortBigwigName, color => 'black' };
    }
  }

  if (($applicationType || '') eq 'jbrowse2') {
    return unless(@multiUrls);
    my $track = ApiCommonModel::Model::JBrowseTrackConfig::MultiBigWigTrackConfig::XYLine->new({
      application_type => $applicationType,
      organism_abbrev  => $organismAbbrev,
      project_name     => $projectName,
      build_number     => $buildNumber,
      multi_urls       => [sort { $a->{name} cmp $b->{name} } @multiUrls],
      category         => "Transcriptomics",
      subcategory      => "RNA-Seq",
      label            => "Combined RNA-Seq",
      dataset_name     => "Combined_RNA-Seq",
      study_display_name => "Combined RNA-Seq",
      has_alignment    => 0,
    })->getConfigurationObject();
    push @{$result->{tracks}}, $track if($track);
    return;
  }

  if (@urlArray) {
    my $alignment = {
      storeClass     => "MultiBigWig/Store/SeqFeature/MultiBigWig",
      urlTemplates   => \@urlArray,
      showTooltips   => JSON::true,
      key            => "${genomeName} combined RNAseq plot",
      label          => "${genomeName} combined RNAseq plot",
      type           => "MultiBigWig/View/Track/MultiWiggle/MultiXYPlot",
      category       => "Transcriptomics",
      autoscale      => "local",
      yScalePosition => "left",
      style          => { height => "40" },
      metadata       => {
        subcategory => "RNA-Seq",
        dataset     => "Combined all RNA-Seq data for ${genomeName}",
        trackType   => "Multi XY plot",
        alignment   => "Unique",
      },
    };
    push @{$result->{tracks}}, $alignment;
  }
}


sub addProteinExpressionMassSpec {

  my ($result, $datasetProperties, $nameForFileNames, $organismAbbrev, $projectName, $buildNumber, $applicationType, $datasetProps, $webservicesDir) = @_;
  my $proteinExpressionMassSpecDatasets = $datasetProperties->{protexpmassspec} ? $datasetProperties->{protexpmassspec} : {};

  foreach my $dataset (sort keys %$proteinExpressionMassSpecDatasets) {
    next unless($dataset =~ /_massSpec_/);

    my $experimentName = $proteinExpressionMassSpecDatasets->{$dataset}->{name};
    my $datasetDisplayName = $proteinExpressionMassSpecDatasets->{$dataset}->{datasetDisplayName};
    my $datasetPresenterId = $proteinExpressionMassSpecDatasets->{$dataset}->{presenterId};
    my $category = $proteinExpressionMassSpecDatasets->{$dataset}->{datasetClassCategory};

    my $datasetExtdbName = $proteinExpressionMassSpecDatasets->{$dataset}->{datasetExtdbName};

    my $summary = $proteinExpressionMassSpecDatasets->{$dataset}->{summary};
    $summary =~ s/\n/ /g;
    my $shortAttribution = $proteinExpressionMassSpecDatasets->{$dataset}->{shortAttribution};

    # TODO - no need to remove "()" around attribution
    $shortAttribution =~s/\((.*)\)/$1/;

    my $relativePathToGffFile = "${nameForFileNames}/massSpec/gff/${datasetExtdbName}/ms_peptides_genome_align.gff.gz";

    my $massSpec =
			ApiCommonModel::Model::JBrowseTrackConfig::ProteinExpressionMassSpec->new({
																																								 project_name => $projectName,
																																								 build_number => $buildNumber,
																																								 relative_path_to_file => $relativePathToGffFile,
																																								 application_type => $applicationType,
																																								 organism_abbrev => $organismAbbrev,
																																								 key => "${datasetDisplayName}  MS/MS Peptides  $shortAttribution",
																																								 label => "${dataset}",
																																								 dataset_name => $dataset,
																																								 attribution => $shortAttribution,
																																								 study_display_name => $datasetDisplayName,
																																								 summary => $summary,
																																								 application_type => $applicationType,
																																								 organism_abbrev => $organismAbbrev,
																																								 dataset_presenter_id => $datasetPresenterId,
																																								})->getConfigurationObject();

    push @{$result->{tracks}}, $massSpec;
  }
}

sub addSmallNcRnaSeq {
  my($datasetProperties, $projectName, $buildNumber, $nameForFileNames, $applicationType, $result, $organismAbbrev) = @_;

   my $smallNcRnaSeqDatasets = $datasetProperties->{smallncrnaseq} ? $datasetProperties->{smallncrnaseq} : {};
   foreach my $dataset (sort keys %$smallNcRnaSeqDatasets){

    next unless($dataset =~ /smallNcRna/);

    my $experimentName = $smallNcRnaSeqDatasets->{$dataset}->{experimentName};
    my $datasetDisplayName = $smallNcRnaSeqDatasets->{$dataset}->{datasetDisplayName};
    my $summary = $smallNcRnaSeqDatasets->{$dataset}->{summary};
    $summary =~ s/\n/ /g;
    my $shortAttribution = $smallNcRnaSeqDatasets->{$dataset}->{shortAttribution};

    # This is incorrect:
    # my ($sampleName) = $dataset =~ /${organismAbbrev}_${experimentName}_(.+)_smallNcRnaSample_RSRC/;

    my $sampleName = $experimentName;  # e.g: Gregory_ME49_ncRNA
    $sampleName =~s/.*_(.*)_ncRNA/$1/; # ME49


    # Example: EhistolyticaHM1IMSS/bam/Singh_Small_RNA/Rahman/Rahman.bam
    #my $bamUrl = "/a/service/jbrowse/store?data=" . uri_escape_utf8("${nameForFileNames}/bam/$experimentName/${sampleName}/${sampleName}.bam");
    my $relativePathToBamFile = "${nameForFileNames}/bam/$experimentName/${sampleName}/${sampleName}.bam";

    my $alignment = ApiCommonModel::Model::JBrowseTrackConfig::SmallNcRnaSeq->new({
                                                                                                project_name => $projectName,
                                                                                                build_number => $buildNumber,
                                                                                                relative_path_to_file => $relativePathToBamFile,
												dataset_name => $dataset,
                                                                                                attribution => $shortAttribution,
                                                                                                study_display_name => $datasetDisplayName,
                                                                                                description => $summary,
                                                                                                application_type => $applicationType,
                                                                                                organism_abbrev => $organismAbbrev,
                                                                                                summary => $summary,
                                                                                                #url_template => $bamUrl,
                                                                                                label => "$sampleName Small Non-coding RNAs",
                                                                                                key => "$sampleName Small Non-coding RNAs",
                                                                                              })->getConfigurationObject();
      push @{$result->{tracks}}, $alignment;
  }
}


sub addLowComplexity {
  my ($result, $datasetProperties, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev) = @_;

  my $track;
  my $relativePathToBedFile = "${nameForFileNames}/genomeAndProteome/bed/lowComplexity.bed.gz";
  my $summary = "Regions of low sequence complexity, as defined by the SEG algorithm of Wooton and Federhen. A description of the SEG algorithm can be found in Wootton, J.C. and Federhen, S. 1993 Statistics of local complexity in amino acid sequence and sequence database. Comput. Chem. 17149–163.";

  $track = ApiCommonModel::Model::JBrowseTrackConfig::LowComplexityTrackConfig->
    new({
	 project_name => $projectName,
	 build_number => $buildNumber,
	 relative_path_to_file => $relativePathToBedFile,
	 application_type => $applicationType,
	 organism_abbrev => $organismAbbrev,
	 summary => $summary,
	 key => "Low Complexity Regions",
	 label => "Low Complexity Regions",
	})->getConfigurationObject();

   push @{$result->{tracks}}, $track if($track);
}


sub addTandemRepeats {
  my ($result, $datasetProperties, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev) = @_;

  my $track;
  my $relativePathToBedFile = "${nameForFileNames}/genomeAndProteome/bed/tandemRepeats.bed.gz";

  $track = ApiCommonModel::Model::JBrowseTrackConfig::RepeatsTrackConfig->
    new({
	 project_name => $projectName,
	 build_number => $buildNumber,
	 relative_path_to_file => $relativePathToBedFile,
	 application_type => $applicationType,
	 organism_abbrev => $organismAbbrev,
	 key => "Tandem Repeats",
	 label => "Tandem Repeats",
         subcategory => "Sequence composition, complexity and repeats",
	})->getConfigurationObject();

   push @{$result->{tracks}}, $track if($track);
}

sub addRepeatMaskerRepeats {
  my ($result, $datasetProperties, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev) = @_;

  my $track;
  my $relativePathToBedFile = "${nameForFileNames}/genomeAndProteome/bed/blocked.seq.bed.gz";

  $track = ApiCommonModel::Model::JBrowseTrackConfig::RepeatsTrackConfig->
    new({
	 project_name => $projectName,
	 build_number => $buildNumber,
	 relative_path_to_file => $relativePathToBedFile,
	 application_type => $applicationType,
	 organism_abbrev => $organismAbbrev,
	 key => "RepeatMasker Repeats",
	 label => "RepeatMasker Repeats",
         subcategory => "Sequence composition, complexity and repeats",
	})->getConfigurationObject();

   push @{$result->{tracks}}, $track if($track);
}


sub addClonedInsertEnds {
  my ($result, $datasetProperties, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev) = @_;

  my $clonedInsertEndsDatasets = $datasetProperties->{clonedinsertends} ? $datasetProperties->{clonedinsertends} : {};

  foreach my $dataset (sort keys %$clonedInsertEndsDatasets){
    next unless($dataset =~ /clonedInsertEnds/);

    my $datasetName = $clonedInsertEndsDatasets->{$dataset}->{datasetName};
    my $datasetDisplayName = $clonedInsertEndsDatasets->{$dataset}->{datasetDisplayName};
    my $datasetPresenterId = $clonedInsertEndsDatasets->{$dataset}->{datasetPresenterId};
    my $summary = $clonedInsertEndsDatasets->{$dataset}->{summary};
    $summary =~ s/\n/ /g;
    my $shortAttribution = $clonedInsertEndsDatasets->{$dataset}->{shortAttribution}; 

    my $track;
    #my $relativePathToBedFile = "${nameForFileNames}/genomeAndProteome/gff/tbruTREU927_Genbank_BACEnds_clonedInsertEnds_RSRC.gff.gz";
    my $relativePathToGffFile = "${nameForFileNames}/clonedInsertEnds/gff/${datasetName}.gff.gz";
    $track = ApiCommonModel::Model::JBrowseTrackConfig::ClonedInsertEndsTrackConfig->
	new({
	    project_name => $projectName,
	    build_number => $buildNumber,
	    relative_path_to_file => $relativePathToGffFile,
	    application_type => $applicationType,
	    organism_abbrev => $organismAbbrev,
	    key => $datasetDisplayName,
	    label => $datasetDisplayName,
	    subcategory => "Sequence assembly",
	    })->getConfigurationObject();

    push @{$result->{tracks}}, $track if($track);
  }
}



sub addESTs {
  my ($result, $datasetProperties, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev) = @_;

  my $track;

  my $estFilename = "ESTs.gff.gz";

  my $relativePathToGffFile = "${nameForFileNames}/alignedTranscripts/gff/${estFilename}";
  my $fullPathToGffFile = "${webservicesDir}/${projectName}/build-${buildNumber}/${relativePathToGffFile}";

  return unless(-e $fullPathToGffFile);

  $track = ApiCommonModel::Model::JBrowseTrackConfig::EstTrackConfig->
    new({
         project_name => $projectName,
         build_number => $buildNumber,
         relative_path_to_file => $relativePathToGffFile,
         application_type => $applicationType,
         organism_abbrev => $organismAbbrev,
         key => "EST Alignments",
         label => "EST Alignments",
         subcategory => "BLAT and Blast Alignments",
        })->getConfigurationObject();

   push @{$result->{tracks}}, $track if($track);
}

sub addReferenceSequence {
  my ($applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;

  my $relativePathToFastaFile = "/a/service/jbrowse/store?data=" . $nameForFileNames . "/genomeAndProteome/fasta/genome.fasta";

  my $track = ApiCommonModel::Model::JBrowseTrackConfig::ReferenceSequenceTrackConfig->new({
    application_type      => $applicationType,
    organism_abbrev => $organismAbbrev,
    project_name          => $projectName,
    build_number          => $buildNumber,
    relative_path_to_file => $relativePathToFastaFile,
    key                   => "Reference Sequence",
    label                 => "refseqs",
  })->getConfigurationObject();

  push @{$result->{tracks}}, $track if($track);
}

sub addCentromere {
  my ($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;
  my $hasCentromere = $datasetProps->{hasCentromere} ? $datasetProps->{hasCentromere} : {};
  if($hasCentromere == 1) {
    my $relativePathToGffFile = "${nameForFileNames}/genomeBrowser/gff/centromere.gff.gz";
    my $track = ApiCommonModel::Model::JBrowseTrackConfig::CentromereTrackConfig->new({
                                                                                        project_name => $projectName,
                                                                                        build_number => $buildNumber,
                                                                                        relative_path_to_file => $relativePathToGffFile,
                                                                                        application_type => $applicationType,
                                                                                        organism_abbrev => $organismAbbrev,
                                                                                      })->getConfigurationObject();
    push @{$result->{tracks}}, $track;
  };
}


sub addTransposableElements {
  my ($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;
  my $hasTransposableElements = $datasetProps->{hasTransposableElements} ? $datasetProps->{hasTransposableElements} : 0;
  if($hasTransposableElements == 1) {
    my $relativePathToGffFile = "${nameForFileNames}/genomeBrowser/gff/transposableElements.gff.gz";
    my $track = ApiCommonModel::Model::JBrowseTrackConfig::TransposableElements->new({
                                                                                       project_name          => $projectName,
                                                                                       build_number          => $buildNumber,
                                                                                       relative_path_to_file => $relativePathToGffFile,
                                                                                       application_type      => $applicationType,
                                                                                       organism_abbrev => $organismAbbrev,
                                                                                     })->getConfigurationObject();
    push @{$result->{tracks}}, $track;
  }
}


sub addMicrosatelliteSts {
  my ($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;
  my $hasMicrosatelliteSts = $datasetProps->{hasMicrosatelliteSts} ? $datasetProps->{hasMicrosatelliteSts} : 0;
  if($hasMicrosatelliteSts == 1) {
    my $relativePathToGffFile = "${nameForFileNames}/genomeBrowser/gff/microsatelliteSts.gff.gz";
    my $track = ApiCommonModel::Model::JBrowseTrackConfig::MicrosatelliteStsTrackConfig->new({
                                                                                               project_name          => $projectName,
                                                                                               build_number          => $buildNumber,
                                                                                               relative_path_to_file => $relativePathToGffFile,
                                                                                               application_type      => $applicationType,
                                                                                               organism_abbrev => $organismAbbrev,
                                                                                             })->getConfigurationObject();
    push @{$result->{tracks}}, $track;
  }
}


sub addHaplotypeBlock {
  my ($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;
  my $hasHaplotypeBlock = $datasetProps->{hasHaplotypeBlock} ? $datasetProps->{hasHaplotypeBlock} : 0;
  if($hasHaplotypeBlock == 1) {
    my $relativePathToGffFile = "${nameForFileNames}/genomeBrowser/gff/haplotypeBlock.gff.gz";
    my $track = ApiCommonModel::Model::JBrowseTrackConfig::HaplotypeBlockTrackConfig->new({
                                                                                            project_name          => $projectName,
                                                                                            build_number          => $buildNumber,
                                                                                            relative_path_to_file => $relativePathToGffFile,
                                                                                            application_type      => $applicationType,
                                                                                            organism_abbrev => $organismAbbrev,
                                                                                          })->getConfigurationObject();
    push @{$result->{tracks}}, $track;
  }
}


sub addFeatureBindingSite {
  my ($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;
  my $hasFeatureBindingSite = $datasetProps->{hasFeatureBindingSite} ? $datasetProps->{hasFeatureBindingSite} : 0;
  if($hasFeatureBindingSite == 1) {
    my $relativePathToGffFile = "${nameForFileNames}/genomeBrowser/gff/featureBindingSite.gff.gz";
    my $track = ApiCommonModel::Model::JBrowseTrackConfig::BindingSitesTrackConfig->new({
                                                                                          project_name          => $projectName,
                                                                                          build_number          => $buildNumber,
                                                                                          relative_path_to_file => $relativePathToGffFile,
                                                                                          application_type      => $applicationType,
                                                                                          organism_abbrev => $organismAbbrev,
                                                                                        })->getConfigurationObject();
    push @{$result->{tracks}}, $track;
  }
}


sub addScaffolds {
  my ($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;
  my $hasScaffold = $datasetProps->{hasScaffoldGenome} ? $datasetProps->{hasScaffoldGenome} : 0;
  if($hasScaffold == 1) {
    my $relativePathToGffFile = "${nameForFileNames}/genomeBrowser/gff/scaffoldGenome.gff.gz";
    my $track = ApiCommonModel::Model::JBrowseTrackConfig::ScaffoldsTrackConfig->new({
      application_type      => $applicationType,
      organism_abbrev => $organismAbbrev,
      project_name          => $projectName,
      build_number          => $buildNumber,
      relative_path_to_file => $relativePathToGffFile,
    })->getConfigurationObject();
    push @{$result->{tracks}}, $track;
  }
}

# One gene-model track on the genome assembly. JBrowse 1's separate gene density track has
# no v5 counterpart: the feature display gates dense regions itself.
sub addJBrowse2GeneModels {
  my ($result, $organismAbbrev, $projectName, $buildNumber, $nameForFileNames) = @_;

  my %common = (application_type => 'jbrowse2', project_name => $projectName, build_number => $buildNumber);
  my $store = ApiCommonModel::Model::JBrowseTrackConfig::GFFStore->new({
    %common, relative_path_to_file => "${nameForFileNames}/genomeAndProteome/gff/annotated_transcripts.gff.gz"});

  my $track = ApiCommonModel::Model::JBrowseTrackConfig::TrackConfig->new({
    %common,
    organism_abbrev => $organismAbbrev,
    store           => $store,
    label           => "GeneModels",
    id              => "Annotated Transcripts",
    category        => "Gene Models",
    subcategory     => "Transcripts",
    # Noncoding genes lightgrey and UTRs grey: JBrowse 1's synteny gene colours, not the gene track's white UTRs.
    jbrowse2_color     => ApiCommonModel::Model::JBrowseTrackConfig::TrackConfig->veupathJexl('veupathProcessedTranscriptColor', 'lightgrey'),
    jbrowse2_utr_color => 'grey',
  })->getConfigurationObject();

  push @{$result->{tracks}}, $track if($track);
}

sub addGenes {
  my ($result, $orgPublicAbbrev, $projectName, $nameForFileNames) = @_;

  my $urlTemplate = "/a/service/jbrowse/store?data=" . $nameForFileNames . "/genomeAndProteome/gff/annotated_transcripts.gff.gz";
  my $track = {
	       storeClass => "JBrowse/Store/SeqFeature/GFF3Tabix",
	       key => "Annotated Transcripts (UTRs in White when available)",
	       label => "gene",
	       type  => "NeatCanvasFeatures/View/Track/NeatFeatures",
	       category => "Gene Models",
	       unsafePopup => JSON::true,
	       glyph => "NeatCanvasFeatures/View/FeatureGlyph/Gene",
               noncodingType => ["nc_transcript"],
               transcriptType => "{geneTranscriptType}",
	       urlTemplate => $urlTemplate,
	       maxheight => 4000,
	       style => {
                         label => "id",
                         description => "description",
                         showLabels => JSON::true,
			 color => "{processedTranscriptColor}",
			 borderColor=> "{processedTranscriptBorderColor}",
			 unprocessedTranscriptColor=> "{unprocessedTranscriptColor}",
                         topLevelFeaturesPercent => 10,
                         labelScale=> 0.01},
	       metadata => {
			    subcategory => "Transcripts",
			    trackType => "Processed Transcript"
			   },
 	       onClick => {
		   action => "iframeDialog",
		   hideIframeDialogUrl => JSON::true,
		   url => "/a/app/embed-record/gene/{id}?tables=GeneTranscripts,TranscriptDetails,GOTerms,PubMed",
	       },
  };
  push (@{$result->{tracks}}, $track);
}



sub addGeneDensity {
  my ($result, $orgPublicAbbrev, $projectName, $nameForFileNames) = @_;

  my $urlTemplate = "/a/service/jbrowse/store?data=" . $nameForFileNames . "/genomeAndProteome/gff/annotated_transcripts.gff.gz";
  my $track = {
	       storeClass => "JBrowse/Store/SeqFeature/GFF3Tabix",
	       key => "Gene Density",
	       label => "geneDensity",
	       type  => "JBrowse/View/Track/CanvasFeatures",
	       category => "Gene Models",
	       unsafePopup => JSON::true,
	       urlTemplate => $urlTemplate,
	       maxFeatureScreenDensity => 0,
	       histograms => {
                              color  => "goldenrod",
                              height => 100,
                            },
	      };
  push (@{$result->{tracks}}, $track);
}

sub addSynteny {
  my ($applicationType, $dbh, $result, $organismAbbrev, $projectName) = @_;

  return unless ($applicationType eq 'jbrowse' );
  # Requires public_abbrev here!
  my $sql = "WITH proj AS (
                SELECT project_id FROM APIDBTUNING.ORGANISMATTRIBUTES WHERE internal_abbrev = ?
             )
             select otr.organism, oa.internal_abbrev as public_abbrev, otr.phylum, otr.genus, otr.species, otr.kingdom, otr.class, gt.gtracks
            from webready.OrganismSelectTaxonRank_p otr
               , APIDBTUNING.ORGANISMATTRIBUTES oa
               JOIN proj ON oa.PROJECT_ID = proj.project_id
               RIGHT JOIN (select * from APIDBTUNING.GBROWSETRACKSORGANISM where type = 'synteny' ) gt
                ON oa.ORGANISM_NAME = gt.organism
            where oa.ORGANISM_NAME = otr.organism
            and oa.IS_ANNOTATED_GENOME = 1
            order by oa.internal_abbrev";

  my $hasSyntenyTracks = 0;

  my $orgGTracks;
  my %subtracks;
  my %defaults;

  my $taxonNamesToNode = {};
  my $rootNode = _Tree->new({_name => 'root'});
  my $refOrganism;


  my $sh = $dbh->prepare($sql);
  $sh->execute($organismAbbrev);
  while(my ($organism, $publicAbbrev, $phylum, $genus, $species, $kingdom, $class, $gTracks) = $sh->fetchrow_array()) {
    if($publicAbbrev eq $organismAbbrev) {
      $hasSyntenyTracks = 1;
      $gTracks =~ s/^.+Synteny\///;
      %defaults = map { $_ => 1 } split(/\+/, $gTracks);
      $refOrganism = $organism;
    }
    my $kingdomNode = &makeTreeNode('k_' . $rootNode, $kingdom, $taxonNamesToNode, $rootNode);
    my $phylumNode = &makeTreeNode('p_' . $kingdom, $phylum, $taxonNamesToNode, $kingdomNode);
    my $classNode = &makeTreeNode('c_'. $phylum, $class, $taxonNamesToNode, $phylumNode);
    my $genusNode = &makeTreeNode('g_'. $class, $genus, $taxonNamesToNode, $classNode);
    my $speciesNode = &makeTreeNode('s_'. $genus, $species, $taxonNamesToNode, $genusNode);
    my $strainNode = &makeTreeNode('', $organism, $taxonNamesToNode, $speciesNode);

    # stuff these things in the leaf nodes
    $strainNode->setAbbrev($publicAbbrev);
    $strainNode->setFeatureFilters({ "taxon" => $organism});
    $strainNode->setMetadata({"Kingdom" => $kingdom,
                              "Phylum" => $phylum,
                              "Class" => $class,
                              "Genus" => $genus,
                              "Species" => $species 
                             });
  }
  $sh->finish();

  if($hasSyntenyTracks) {
    my $subtracksAr = [];

    my $refOrganismNode = $taxonNamesToNode->{$refOrganism};

    &addSubtracks($subtracksAr, $refOrganismNode, $taxonNamesToNode, \%defaults, $organismAbbrev);

    my $syntenyTrack = {storeClass => "EbrcTracks/Store/SeqFeature/REST",
                        baseUrl => "/a/service/jbrowse",
                        type => "EbrcTracks/View/Track/Synteny",
                        transcriptType => "processed_transcript",
                        noncodingType => ["nc_transcript"],
                        glyph => "function(f){return f.get('syntype') === 'span' ? 'JBrowse/View/FeatureGlyph/Box' : 'JBrowse/View/FeatureGlyph/Gene'; }",
                        subParts => "CDS,UTR,five_prime_UTR,three_prime_UTR,nc_exon,pseudogenic_exon,RNA",
                        key => "Syntenic Sequences and Genes (Shaded by Orthology)",
                        label => "Syntenic Sequences and Genes (Shaded by Orthology)",
                        region_feature_densities => "function(){return false}",
                        category => "Comparative Genomics",
			unsafePopup => JSON::true,
                        geneGroupAttributeName => "orthomcl_name",
                        displayMode => "normal",

                        style => {
                          color => "{syntenyColorFxn}",
                          unprocessedTranscriptColor => "lightgrey",
                          utrColor => "grey",
#                          borderWidth => 4,
                          connectorThickness => "function(f){return f.get('syntype') === 'span' ? 3 : 1; }",
                          showLabels => "function(){return false}",
                          strandArrow => "function(f){return f.get('syntype') === 'span' ? false : true; }",
                          height => "function(f){return f.get('syntype') === 'span' ? 2 : 5; }",
#                          height => 5,
                          marginBottom => 0,
                       },
                        metadata => {
                          subcategory => "Orthology and Synteny",
                          trackType => 'Segments',
                        },
                        query => {'feature' => "gene:syntenyJBrowseScaled",
                                  'projectName' => $projectName,
                                  'orgAbbrev' => $organismAbbrev,
                        },
                        subtracks => $subtracksAr,
                        onClick => {
                          content => "{syntenyTitleFxn}",
                        },
                        menuTemplate => [
                          {label => "View Details", 
                           content => "{syntenyTitleFxn}",
                          },
                          {label => "View Gene or Sequence Page",
                           title => "function(track,f) { return f.get('syntype') == 'span' ? f.get('contig') : f.get('name'); }", 
                           iconClass => "dijitIconDatabase", 
                           action => "iframeDialog", 
                           url => "function(track,f) { return f.get('syntype') == 'span' ? '/a/app/record/genomic-sequence/' + f.get('contig') : '/a/app/record/gene/' + f.get('name') }"}
                            ],
    };

#       my $syntenyTrack = ApiCommonModel::Model::JBrowseTrackConfig::SyntenyTrackConfig->new({
# 												application_type => $applicationType,
#                                                                                                 key => "Syntenic Sequences and Genes (Shaded by Orthology)",
#                                                                                                 label => "Syntenic Sequences and Genes (Shaded by Orthology)",
#                                                                                                 subTracks => $subtracksAr,
#                                                                                               })->getConfigurationObject();

    push @{$result->{tracks}}, $syntenyTrack;


  }
}


sub addSubtracks {
  my ($subtracks, $node, $taxonNamesToNode, $defaults, $organismAbbrev) = @_;

  return if($node->getAlreadySeen());
  return if($node->isRoot());

  if($node->isLeaf()) {
    my $abbrev = $node->getAbbrev();

    foreach my $type ("gene", "span") {
      my $metadataClone = dclone $node->getMetadata();
      my $ffClone = dclone $node->getFeatureFilters();
      $ffClone->{syntype} = $type;

      my $label = "${abbrev}_${type}";

      my $visible = $abbrev eq $organismAbbrev || $defaults->{$label} ? 'true' : 'false';

      my $subtrack = {featureFilters => $ffClone,
                      metadata => $metadataClone,
                      label => "$abbrev $type",
                      visible => $visible
      };
      push @$subtracks, $subtrack;
    }
  }
  else {
    my $children = $node->getChildren();

    foreach my $child (@$children) {
      &addSubtracks($subtracks, $child, $taxonNamesToNode, $defaults, $organismAbbrev);
    }
  }

  $node->setAlreadySeen(1);

  my $parent = $node->getParent();
  
  &addSubtracks($subtracks, $parent, $taxonNamesToNode, $defaults, $organismAbbrev);
}


sub makeTreeNode {
  my ($prefix, $name, $taxonNamesToNode, $parentNode) = @_;

  my $key = $prefix . $name;

  my $node = $taxonNamesToNode->{$key};
  unless($node) {
    $node = _Tree->new({_parent => $parentNode, _name => $name});
    $parentNode->addChild($node);
  }
  
  $taxonNamesToNode->{$key} = $node;

  return $node;
}


# The dnaseq pipeline's merged annotated VCF: one call set per organism, merged across every
# DNASeq experiment. This is the JBrowse face of the Variant record, and it replaces the
# "SNPs by coding potential" unified SNP track that used to be emitted here (backed by the
# SNP:Population REST feature, part of the SNP infrastructure the Variant record supersedes;
# already unreachable, since no organism in build 71 set the hasSnp property that gated it).
#
# It lives on this ORGANISM-SPECIFIC endpoint rather than the dnaseq one for two reasons.
# It is a per-organism file, so it never belonged in a per-dataset loop. And the gene page's
# SNP links use the geneticVariationTracks set, which includes this endpoint's ~100 tracks
# but not dnaseq's ~1600 - putting the VCF here means those links no longer load and parse
# every per-sample coverage and density track just to draw variants.
sub addMergedShortVariants {
  my ($applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $webservicesDir, $organismAbbrev) = @_;

  my $relativePathToVcfFile = "$nameForFileNames/dnaseq/vcf/merged.ann.vcf.gz";

  # Not every organism has a merged call set; absence is normal and silent.
  return unless(-e "$webservicesDir/$projectName/build-$buildNumber/$relativePathToVcfFile");

  my $track = ApiCommonModel::Model::JBrowseTrackConfig::VariantTrackConfig->new({
    project_name          => $projectName,
    build_number          => $buildNumber,
    application_type      => $applicationType,
    organism_abbrev => $organismAbbrev,
    organism_abbrev       => $organismAbbrev,
    relative_path_to_file => $relativePathToVcfFile,
    key                   => "Short Variants (SNPs and Indels) - DNA-Seq Samples within Organism",
    label                 => "${organismAbbrev}_dnaseq_merged_short_variants",
    study_display_name    => "All DNA-Seq samples",
    # Doubles as the legend: shape and colour - set by VariantTrackConfig, not here - are
    # the only channels distinguishing variant type and effect on screen.
    summary               => "Single nucleotide variants and short indels called across "
                           . "every DNA-Seq sample for this organism, merged into one "
                           . "annotated call set. Substitutions are drawn as diamonds and "
                           . "indels as boxes. Colour shows the most severe predicted "
                           . "effect: red = truncation or stop gained, purple = "
                           . "non-synonymous, green = synonymous, blue = intron or other.",
    # Empty rather than undef on purpose: getMetadata uri_unescapes attribution
    # unconditionally, and an undef there warns - which, because the service merges this
    # process's stderr into its stdout, would corrupt the JSON response.
    attribution           => "",
  })->getConfigurationObject();

  push @{$result->{tracks}}, $track if($track);
}


sub addUnifiedMassSpec {
  my ($datasetProps, $applicationType, $result, $nameForFileNames, $projectName, $buildNumber, $organismAbbrev) = @_;
  my $hasMassSpec = $datasetProps->{hasUnifiedGenomicMassSpec} ? $datasetProps->{hasUnifiedGenomicMassSpec} : 0;
  if($hasMassSpec == 1) {
    my $relativePathToGffFile = "${nameForFileNames}/genomeBrowser/gff/unifiedGenomicMassSpec.gff.gz";
    my $unifiedMassSpecTrack = ApiCommonModel::Model::JBrowseTrackConfig::UnifiedMassSpecTrackConfig->new({
      application_type      => $applicationType,
      organism_abbrev => $organismAbbrev,
      project_name          => $projectName,
      build_number          => $buildNumber,
      relative_path_to_file => $relativePathToGffFile,
    })->getConfigurationObject();
    push @{$result->{tracks}}, $unifiedMassSpecTrack;
  }
}



sub addChipChipTracks {
  my ($result, $datasetProperties, $webservicesDir, $projectName, $buildNumber, $nameForFileNames, $applicationType, $organismAbbrev) = @_;

  my $chipChipDatasets = $datasetProperties->{chipchip} ? $datasetProperties->{chipchip} : {};

  # get sample names for each dataset
  my $dataFile = "/var/www/Common/apiSiteFilesMirror/webServices/$projectName/build-${buildNumber}/${nameForFileNames}/genomeBrowser/config/jbrowse.conf";
  my %cc_data;  #to store sample names for each dataset

  open my $fh, '<', $dataFile or die "Could not open file '$dataFile': $!";
  while (my $line = <$fh>) {
    chomp $line;
    if ($line =~ /^chipchip::/ && $line =~ /::panName=/) {
      my @parts = split(/::/, $line);
      my $dataset_key = $parts[1];
      my $pan_name_part = $parts[-1];
      my $sample_name;
      if ($pan_name_part =~ /^panName=(.*)$/) {
	$sample_name = $1;
	$sample_name =~ s/_peaks\s+\(ChIP-chip\)$//;
	push @{$cc_data{$dataset_key}}, $sample_name;
      }
    }
  }
  close $fh;
  #print Dumper \%cc_data;

  # get data from auto_generated prop file
  foreach my $dataset (sort keys %$chipChipDatasets){
    next unless($dataset =~ /chipChipExper/);

    foreach my $sample (@{$cc_data{$dataset}}) { # for each
      # These two push their track onto $result->{tracks} themselves.  Their
      # last statement is that push, so they return its value -- the new array
      # length -- and pushing that here appended a bare integer after every
      # ChIP-chip track (56 of them for tgonME49, 28 for pfal3D7).
      &makeChipChipPeak($result, $datasetProperties, $webservicesDir, $projectName, $buildNumber, $nameForFileNames, $applicationType, $sample, $dataset, $organismAbbrev);
      &makeChipChipSmoothed($result, $datasetProperties, $webservicesDir, $projectName, $buildNumber, $nameForFileNames, $applicationType, $sample, $dataset, $organismAbbrev);
    }
  }
}


sub makeChipChipPeak {
  my ($result, $datasetProperties, $webservicesDir, $projectName, $buildNumber, $nameForFileNames, $applicationType, $sample, $dataset, $organismAbbrev) = @_;
  my $chipChipDatasets = $datasetProperties->{chipchip};
  my $datasetName = $chipChipDatasets->{$dataset}->{datasetName};
  my $datasetDisplayName = $chipChipDatasets->{$dataset}->{datasetDisplayName};
  my $datasetPresenterId = $chipChipDatasets->{$dataset}->{datasetPresenterId};
  my $summary = $chipChipDatasets->{$dataset}->{summary};
  $summary =~ s/\n/ /g;
  my $shortAttribution = $chipChipDatasets->{$dataset}->{shortAttribution}; 

  my $cutoff = $datasetProperties->{$dataset}->{cutoff} || 0;
  my $colorFunction = $cutoff ? "colorSegmentByScore" : "chipColor";
  #print Dumper "PEAK nameForFileNames $nameForFileNames";
  my $relativePath = "${nameForFileNames}/chipChip/bed/${datasetName}/${sample}_peaks.bed.gz";

  my $peaks = ApiCommonModel::Model::JBrowseTrackConfig::ChipChipPeakTrackConfig->new({
										       dataset_name => $dataset,
										       study_display_name => $datasetDisplayName,
										       attribution => $shortAttribution,
										       description => $summary,
										       application_type => $applicationType,
										       organism_abbrev => $organismAbbrev,
										       label => "$sample - peaks",
										       key => "$sample - peaks",
										       dataset_presenter_id => $datasetPresenterId,
										       summary => $summary,
										       relative_path_to_file => $relativePath,
										       project_name => $projectName,
										       build_number => $buildNumber,
										      })->getConfigurationObject();

  push @{$result->{tracks}}, $peaks;

}

sub makeChipChipSmoothed {
  my ($result, $datasetProperties, $webservicesDir, $projectName, $buildNumber, $nameForFileNames, $applicationType, $sample, $dataset, $organismAbbrev) = @_;
  my $chipChipDatasets = $datasetProperties->{chipchip};
  my $datasetName = $chipChipDatasets->{$dataset}->{datasetName};
  my $datasetDisplayName = $chipChipDatasets->{$dataset}->{datasetDisplayName};
  my $datasetPresenterId = $chipChipDatasets->{$dataset}->{presenterId};
  my $summary = $chipChipDatasets->{$dataset}->{summary};
  $summary =~ s/\n/ /g;
  my $shortAttribution = $chipChipDatasets->{$dataset}->{shortAttribution};
  #print Dumper "SMOOTHED nameForFileNames $nameForFileNames";
  my $relativePath = "${nameForFileNames}/chipChip/bigwig/${datasetName}/${sample}.bw";

  my $smoothed = ApiCommonModel::Model::JBrowseTrackConfig::ChipChipSmoothedTrackConfig->new({
											      dataset_name  => $dataset,
											      study_display_name => $datasetDisplayName,
											      attribution => $shortAttribution,
											      study_display_name => $datasetDisplayName,
											      description => $summary,
											      application_type => $applicationType,
											      organism_abbrev => $organismAbbrev,
											      label => "$sample - smoothed",
											      key => "$sample - smoothed",
											      summary => $summary,
											      relative_path_to_file => $relativePath,
											      cov_max_score_default => 1000, # default
											      cov_min_score_default => 0,    # default
											      project_name => $projectName,
											      build_number => $buildNumber,
											     })->getConfigurationObject();
  push @{$result->{tracks}}, $smoothed;
}


sub addCnvArray {
  my ($result, $projectName, $applicationType, $webservicesDir, $nameForFileNames, $buildNumber, $organismAbbrev) = @_;

  my $datasetName = 'tcruCLBrenerEsmeraldo-like_cghArrayExper_Tarelton_GSE23576_CNV_RSRC';
  my $bigwigDir = "${webservicesDir}/${projectName}/build-${buildNumber}/${nameForFileNames}/cghArray/bigwig/${datasetName}";

  my $summary = "Comparative Genomic Hybridization to determine regions of significant Copy Number Variation in <i>T. cruzi</i> strains with strain CL Brener as reference. Type I strains used include: Brazil, Chinata, Colombiana, M78, Montalvania, PalDa1 (clone 9), SylvioX10/4, TCC, TEDa2 (clone 4), TEP6 (clone 5). Type II-VI strains used include: Esmeraldo, M5631, Tu18 (clone 1), Tulahuen, wtCL, Y. Scores from Type I strain is shown in Green and from Type II-VI are show in Brown. Score value represents the number of strains showing CNV , with a postive score implying amplification and a negative score implying deletion with respect to CL Brener. CNV criteria: minimum log2 ratio of signal intensities (test strain/reference) +/- 0.6, minimum number of probes 5. For more details refer the following manuscript: <a href=\"http://www.ncbi.nlm.nih.gov/pmc/articles/PMC3060142/\">Widespread, focal copy number variations (CNV) and whole chromosome aneuploidies in Trypanosoma cruzi strains revealed by array comparative genomic hybridization</a> ";

  foreach my $bwFile (glob("${bigwigDir}/*.bw")) {
    my $sample = $bwFile;
    $sample =~ s{.*/}{};
    $sample =~ s/\.bw$//;

    my $relativePath = "${nameForFileNames}/cghArray/bigwig/${datasetName}/${sample}.bw";

    my $cnv = ApiCommonModel::Model::JBrowseTrackConfig::CnvArrayTrackConfig->new({
                                                                                    dataset_name          => $datasetName,
                                                                                    study_display_name    => "Comparative Genomic Hybridizations of 33 strains",
                                                                                    description           => $summary,
                                                                                    application_type      => $applicationType,
                                                                                    organism_abbrev => $organismAbbrev,
                                                                                    name                  => $sample,
                                                                                    label                 => $sample,
                                                                                    key                   => $sample,
                                                                                    relative_path_to_file => $relativePath,
                                                                                    project_name          => $projectName,
                                                                                    build_number          => $buildNumber,
                                                                                  })->getConfigurationObject();
    push @{$result->{tracks}}, $cnv;
  }
}


sub addNrdbProteinAlignments {
my ($result, $datasetProperties, $nameForFileNames, $organismAbbrev, $projectName, $buildNumber, $applicationType, $datasetProps, $webservicesDir) = @_;
    my $proteinAlignTrack;

    my $relativePathToGffFile = "${nameForFileNames}/genomeAndProteome/gff/nrProteinToGenome.gff.gz";
    my $fullPathToGffFile = "${webservicesDir}/${projectName}/build-${buildNumber}/${relativePathToGffFile}";

    return unless(-e $fullPathToGffFile);

    my $methodDescription = "<p>NCBI's non redundant collection of proteins (nr) was filtered for deflines matching the Genus of this sequence.  These proteins were aligned using <a href='https://www.ebi.ac.uk/about/vertebrate-genomics/software/exonerate'>exonerate</a>. (protein to genomic sequence)</p>";

    $proteinAlignTrack = ApiCommonModel::Model::JBrowseTrackConfig::NrdbProteinTrackConfig->new({
												project_name => $projectName,
                                                                                                build_number => $buildNumber,
                                                                                                relative_path_to_file => $relativePathToGffFile,
                                                                                                 application_type => $applicationType,
                                                                                                 organism_abbrev => $organismAbbrev,
                                                                                                 summary => $methodDescription,
                                                                                                })->getConfigurationObject();
    push @{$result->{tracks}}, $proteinAlignTrack;

}


# sub addPopsets {
#   my ($dbh, $result) = @_;

#   my $sql = "select count(*) from apidbtuning.popsetAttributes";

#   my $sh = $dbh->prepare($sql);
#   $sh->execute();
#   my $count = $sh->fetchrow_array();
#   $sh->finish();
#   if($count > 0) {

#     my $track = {storeClass => "JBrowse/Store/SeqFeature/REST",
#                  baseUrl => "/a/service/jbrowse",
#                  type => "JBrowse/View/Track/CanvasFeatures",
#                  glyph => "JBrowse/View/FeatureGlyph/Box",
#                  key => "Popset Isolate Sequence Alignments",
#                  label => "popsetIsolates",
# 		 maxFeatureScreenDensity => 0.03,
#                  region_feature_densities => "function(){return true}",
#                  category => "Sequence Analysis",
#                  displayMode => "compact",
#                  style => {
#                    color => "{popsetColor}",
#                  },
#                  metadata => {
#                    subcategory => "BLAT and Blast Alignments",
#                    trackType => 'Segments',
#                  },
#                  query => {'feature' => "match:IsolatePopset",
#                  },
#                  onClick => {
#                    content => "{popsetDetails}",
#                  },
#                  menuTemplate =>
# 		 [
# 		  {label => "View Details",
# 		   content => "{popsetDetails}",
# 		  },
# 		  {label => "View Popset Sequence Page",
# 		   title => "{popsetDetails}",
# 		   iconClass => "dijitIconDatabase",
# 		   action => "newWindow",
# 		   url => "/a/app/record/popsetSequence/{name}",
# 		  },
# 		 ],
# 		};
#     push @{$result->{tracks}}, $track;
#   }
# }

sub addOrfs {
  my ($result, $datasetProps, $webservicesDir, $nameForFileNames, $projectName, $applicationType, $buildNumber, $organismAbbrev) = @_;
	my $relativePathToGffFile = "${nameForFileNames}/genomeAndProteome/gff/Orf50.gff.gz";

	my $track = ApiCommonModel::Model::JBrowseTrackConfig::OrfTrackConfig->new({
																																							project_name => $projectName,
																																							build_number => $buildNumber,
																																							relative_path_to_file => $relativePathToGffFile,
																																							application_type => $applicationType,
																																							organism_abbrev => $organismAbbrev
																																						 })->getConfigurationObject();

	push @{$result->{tracks}}, $track;
}


sub addAuxiliaryUtrAnnotations {
  my ($result, $nameForFileNames, $projectName, $buildNumber, $applicationType, $organismAbbrev) = @_;

  my $auxiliaryDir = "/var/www/Common/apiSiteFilesMirror/auxiliary/TriTrypDB/UTR_annotations";

  foreach my $gffFile (glob("${auxiliaryDir}/${nameForFileNames}*_jbrowse.gff.gz")) {
    my $basename = (split '/', $gffFile)[-1];

    my $displayName = $basename;
    $displayName =~ s/^${nameForFileNames}_//;
    $displayName =~ s/_jbrowse\.gff\.gz$//;
    $displayName =~ s/_/ /g;

    my $label = $basename;
    $label =~ s/_jbrowse\.gff\.gz$//;

    my $relativePathToFile = "TriTrypDB/UTR_annotations/${basename}";

    my $track = ApiCommonModel::Model::JBrowseTrackConfig::AuxiliaryGffTrackConfig->new({
      project_name          => $projectName,
      build_number          => $buildNumber,
      relative_path_to_file => $relativePathToFile,
      application_type      => $applicationType,
      organism_abbrev => $organismAbbrev,
      key                   => $displayName,
      label                 => $label,
      category              => "Gene Models",
      subcategory           => "UTR Annotations",
    })->getConfigurationObject();

    push @{$result->{tracks}}, $track if $track;
  }
}


sub addAntismash {
  my ($result, $nameForFileNames, $webservicesDir, $projectName, $applicationType, $buildNumber, $organismAbbrev) = @_;

  # These reference genomes returned no result for antismash so no track should be shown
  my %excludeOrganisms = ("AastaciAPO3" => 1,
                          "Acandida2VRR" => 1,
                          "AeuteichesMF1" => 1,
                          "AinvadansNJM9701" => 1,
                          "AlaibachiiNc14" => 1,
                          "BlactucaeSF5" => 1,
                          "GirregulareDAOMBR486" => 1,
                          "GiwayamaeDAOMBR242034" => 1,
                          "GultimumDAOMBR144" => 1,
                          "HarabidopsidisEmoy2" => 1,
                          "PaphanidermatumDAOMBR444" => 1,
                          "ParrhenomanesATCC12531" => 1,
                          "Pcactorum10300" => 1,
                          "PcapsiciLT1534" => 1,
                          "PcinnamomiGKB4" => 1,
                          "PeffusaR13" => 1,
                          "PinfestansT30-4" => 1,
                          "PinsidiosumPi-s" => 1,
                          "Ppalmivorasbr112.9" => 1,
                          "PparasiticaINRA-310" => 1,
                          "PsojaeP6497" => 1,
                          "PvexansDAOMBR484" => 1,
                          "SdiclinaVS20" => 1,
      );

  return if($excludeOrganisms{$nameForFileNames});
  my $relativePathToGffFile = "${nameForFileNames}/genomeAndProteome/gff/antismash.gff.gz";

  # The file was sorted.gff.gz through build-70; skip the track rather than
  # serve a broken one if it is missing or renamed again.
  return unless -s "${webservicesDir}/${projectName}/build-${buildNumber}/${relativePathToGffFile}";

  my $summary = "Secondary metabolite gene clusters as predicted using antiSmash version 7.1 under default parameters";

  my $antiSmashTrack = ApiCommonModel::Model::JBrowseTrackConfig::AntiSmashTrackConfig->new({
											     project_name => $projectName,
											     build_number => $buildNumber,
											     relative_path_to_file => $relativePathToGffFile,
											     application_type => $applicationType,
											     organism_abbrev => $organismAbbrev,
											     summary => $summary,
											     gene_legend => "<img src='https://microscope.readthedocs.io/en/stable/_images/antiSMASH7_colorcode_features.png'/>",
											     region_legend => "<img src='/a/images/antismash_cluster_colors.png'  height='250' width='250' align=left/>",
											    })->getConfigurationObject();


  push @{$result->{tracks}}, $antiSmashTrack;
  
}

sub addLongReadRNASeq {
  my ($result, $datasetProperties, $nameForFileNames, $webservicesDir, $projectName, $buildNumber, $applicationType, $organismAbbrev) = @_;

   my $LongReadRnaSeqDatasets = $datasetProperties->{longreadrnaseq} ? $datasetProperties->{longreadrnaseq} : {};

   foreach my $dataset (sort keys %$LongReadRnaSeqDatasets){
    next unless($dataset =~ /nanopore_longReadRnaSeq/);


    my $datasetName = $LongReadRnaSeqDatasets->{$dataset}->{datasetName};
    my $datasetDisplayName = $LongReadRnaSeqDatasets->{$dataset}->{datasetDisplayName};
    my $datasetPresenterId = $LongReadRnaSeqDatasets->{$dataset}->{datasetPresenterId};
    my $summary = $LongReadRnaSeqDatasets->{$dataset}->{summary};
    $summary =~ s/\n/ /g;
    my $shortAttribution = $LongReadRnaSeqDatasets->{$dataset}->{shortAttribution}; 

    #----------------------------


    #my $gffUrl = "/a/service/jbrowse/store?data=" . uri_escape_utf8("${nameForFileNames}/longReadRNASeq/gff/${datasetName}/${datasetName}\_sorted_updated.gff.gz");
    my $relativePathToGffFile = "${nameForFileNames}/longReadRNASeq/gff/${datasetName}/${datasetName}\_sorted_updated.gff.gz";      

      my $featuresTrack = ApiCommonModel::Model::JBrowseTrackConfig::LongReadRNASeqTrackConfig->new({
												#url_template => $gffUrl,
												project_name => $projectName,
                                                                                                build_number => $buildNumber,
                                                                                                relative_path_to_file => $relativePathToGffFile,
                                                                                                application_type => $applicationType,
                                                                                                organism_abbrev => $organismAbbrev,
                                                                                                key => "${datasetDisplayName} all models",
                                                                                                label => "${datasetName}_all_models",
												summary => $summary,
												type => "NeatCanvasFeatures/View/Track/NeatFeatures",
												url => "/a/app/embed-record/long_read_transcript/{transcript_id}_${datasetPresenterId}?tables=SampleInfo",
                                                                                              })->getConfigurationObject();


      my $highConfidenceFeaturesTrack = ApiCommonModel::Model::JBrowseTrackConfig::LongReadRNASeqTrackConfig->new({
                                                                                                #url_template => $gffUrl,
                                                                                                project_name => $projectName,
                                                                                                build_number => $buildNumber,
                                                                                                relative_path_to_file => $relativePathToGffFile,
                                                                                                application_type => $applicationType,
                                                                                                organism_abbrev => $organismAbbrev,
                                                                                                key => "${datasetDisplayName} high confidence models (> 5 supporting reads)",
                                                                                                label => "${datasetName}_high_confidence_models",
                                                                                                summary => $summary,
                                                                                                type => "EbrcTracks/View/Track/GFFByReadCount",
												url => "/a/app/embed-record/long_read_transcript/{transcript_id}_${datasetPresenterId}?tables=SampleInfo",
                                                                                              })->getConfigurationObject();

    push @{$result->{tracks}}, $highConfidenceFeaturesTrack;
	push @{$result->{tracks}}, $featuresTrack; 


    #----------------------------
    my $metadataFile = "${webservicesDir}/$projectName/build-${buildNumber}/${nameForFileNames}/longReadRNASeq/bam/${datasetName}/metadata.txt";

    open(FILE, $metadataFile) or die "Cannot open file $metadataFile for reading: $!";
    while(<FILE>) {
      chomp;
      my ($sampleType, $sampleFile, $sampleDisplayName) = split(/\t/, $_);


      #my $bamUrl = "/a/service/jbrowse/store?data=" . uri_escape_utf8("${nameForFileNames}/longReadRNASeq/bam/${datasetName}/${sampleFile}");
       my $relativePathToBamFile = "${nameForFileNames}/longReadRNASeq/bam/${datasetName}/${sampleFile}";

       my $alignment = ApiCommonModel::Model::JBrowseTrackConfig::AlignmentsTrackConfig->new({	
												skip_histograms => "true",
												#url_template => "$bamUrl",
                                                                                                project_name => $projectName,
                                                                                                build_number => $buildNumber,
                                                                                                relative_path_to_file => $relativePathToBamFile,
												application_type => $applicationType,
												organism_abbrev => $organismAbbrev,
												key => "${sampleDisplayName} long read RNA-Seq",
												label => "${sampleDisplayName} long read RNA-Seq",
												type => "JBrowse/View/Track/Alignments2",
												category => "Transcriptomics",
												color_fwd_strand => "#898FD8",
												color_rev_strand => "#EC8B8B",
												trackType => 'Long Read Bam alignment',
                                                                                              })->getConfigurationObject();

      push @{$result->{tracks}}, $alignment;
    }
  }
}



1;


package _Tree; 

use strict;

sub getName {$_[0]->{_name}}

sub setAlreadySeen {$_[0]->{_seen} = $_[1]}
sub getAlreadySeen {$_[0]->{_seen}}

sub setAbbrev {$_[0]->{_abbrev} = $_[1]}
sub getAbbrev {$_[0]->{_abbrev}}

sub setFeatureFilters {$_[0]->{_feature_filters} = $_[1]}
sub getFeatureFilters {$_[0]->{_feature_filters}}

sub setMetadata {$_[0]->{_metadata} = $_[1]}
sub getMetadata {$_[0]->{_metadata}}

sub getParent {$_[0]->{_parent}}

sub getChildren {$_[0]->{_children} || [] }

sub addChild {push @{$_[0]->{_children}}, $_[1]}

sub isLeaf {
  my ($self) = @_;
  my $children = $self->getChildren();
  return scalar @$children == 0;
}

sub isRoot {
  my ($self) = @_;
  return !defined($self->getParent());
}

sub new {
  my ($class, $args) = @_;

  return bless $args, $class;
}

1;
