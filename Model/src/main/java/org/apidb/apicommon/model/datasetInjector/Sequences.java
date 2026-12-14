package org.apidb.apicommon.model.datasetInjector;

import java.util.Map;

import org.apidb.apicommon.datasetPresenter.DatasetInjector;

public class Sequences extends DatasetInjector {

  private static final String DEFAULT_TEMPLATE = "jbrowseAlignedTranscripts";
  private static final String SEGMENTS_TEMPLATE = "jbrowseAlignedTranscriptsSegments";

  @Override
  public void injectTemplates() {

      setShortAttribution();

      // The dataset class names the organism, so trust that over the name-derived guess:
      // the latter stops at the first prefix matching an organism, which is the wrong one
      // when an abbrev prefixes another (lbraMHOMBR75M2904 vs lbraMHOMBR75M2904_2019).
      String declaredOrganismAbbrev = getPropValue("organismAbbrev");
      setOrganismAbbrevFromDatasetName();
      if (declaredOrganismAbbrev != null
          && !declaredOrganismAbbrev.equals(getPropValue("organismAbbrev"))) {
        setPropValue("organismAbbrev", declaredOrganismAbbrev);
        setPropValue("organismAbbrevInternal", declaredOrganismAbbrev);
        Map<String, String> orgProps = getGlobalDatasetProperties().get(
            getPropValue("projectName") + ":" + declaredOrganismAbbrev + "_RSRC");
        if (orgProps != null) {
          setPropValue("organismNameForFiles", orgProps.get("organismNameForFiles"));
        }
      }

      String organismAbbrevDisplay = getPropValue("organismAbbrevDisplay");
      setPropValue("organismAbbrevDisplay", organismAbbrevDisplay.replace(":", ""));

      // A JBrowse config key cannot contain a dot; the urlTemplate keeps the real name.
      setPropValue("trackLabel", getDatasetName().replace('.', '_'));

      // Optional presenter prop jbrowseGlyph: "Segments" renders flat blocks labelled by
      // transcriptid. It stays out of getPropertiesDeclaration, which makes a prop required.
      injectTemplate("Segments".equals(getPropValue("jbrowseGlyph"))
                     ? SEGMENTS_TEMPLATE
                     : DEFAULT_TEMPLATE);
  }

  @Override
  public void addModelReferences() {
  }

  // second column is for documentation
  @Override
  public String[][] getPropertiesDeclaration() {
      String[][] propertiesDeclaration = {
      };
      return propertiesDeclaration;
  }

}
