CREATE TABLE VDI_DATASETS_:VAR1.Study (
  user_dataset_id   VARCHAR(32),
  stable_id         VARCHAR(200) NOT NULL,
  internal_abbrev   VARCHAR(75),
  modification_date DATE         NOT NULL,
  PRIMARY KEY (stable_id),
  UNIQUE (user_dataset_id),
  FOREIGN KEY (user_dataset_id) REFERENCES VDI_CONTROL_:VAR1.dataset(dataset_id)
);

GRANT INSERT, SELECT, UPDATE, DELETE ON VDI_DATASETS_:VAR1.Study TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.Study TO gus_r;

CREATE SEQUENCE VDI_DATASETS_:VAR1.Study_sq;
GRANT SELECT ON VDI_DATASETS_:VAR1.Study_sq TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.Study_sq TO gus_r;

CREATE INDEX study_ix_1 ON VDI_DATASETS_:VAR1.study(stable_id, internal_abbrev);

-----------------------------------------------------------

CREATE VIEW VDI_DATASETS_:VAR1.UserStudyDatasetId AS
SELECT 'EDAUD_' || user_dataset_id AS dataset_stable_id, stable_id AS study_stable_id
FROM VDI_DATASETS_:VAR1.study;

GRANT SELECT ON VDI_DATASETS_:VAR1.UserStudyDatasetId TO gus_r;

-----------------------------------------------------------
CREATE TABLE VDI_DATASETS_:VAR1.EntityTypeGraph (
  stable_id                  VARCHAR(255),
  study_stable_id            VARCHAR(200),
  parent_stable_id           VARCHAR(255),
  internal_abbrev            VARCHAR(50)  NOT NULL,
  description                VARCHAR(4000),
  display_name               VARCHAR(200) NOT NULL,
  display_name_plural        VARCHAR(200),
  has_attribute_collections  NUMERIC(1),
  is_many_to_one_with_parent NUMERIC(1),
  cardinality                NUMERIC(38, 0),
  FOREIGN KEY (study_stable_id) REFERENCES VDI_DATASETS_:VAR1.study(stable_id),
  PRIMARY KEY (stable_id, study_stable_id)
);

GRANT INSERT, SELECT, UPDATE, DELETE ON VDI_DATASETS_:VAR1.EntityTypeGraph TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.EntityTypeGraph TO gus_r;

CREATE SEQUENCE VDI_DATASETS_:VAR1.EntityTypeGraph_sq;
GRANT SELECT ON VDI_DATASETS_:VAR1.EntityTypeGraph_sq TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.EntityTypeGraph_sq TO gus_r;

CREATE INDEX entitytypegraph_ix_1 ON VDI_DATASETS_:VAR1.entitytypegraph(study_stable_id, stable_id, parent_stable_id);
CREATE INDEX entitytypegraph_ix_2 ON VDI_DATASETS_:VAR1.entitytypegraph(parent_stable_id);

---------------------------------------------------------------------

-- Used by the WDK UserDataset record and site search
CREATE TABLE VDI_DATASETS_:VAR1.Variable
(
    stable_id character varying(255) NOT NULL,
    study_stable_id character varying(255) NOT NULL, 
    entity_stable_id character varying(255) NOT NULL,
    dataset_id character varying(255) NOT NULL,
    definition text,
    display_name text,
    data_shape text,
    data_type text,
    display_range_max text,
    display_range_min text,
    provider_label text,
    hidden text,
  FOREIGN KEY (dataset_id) REFERENCES VDI_DATASETS_:VAR1.study(user_dataset_id),
  FOREIGN KEY (study_stable_id, entity_stable_id) REFERENCES VDI_DATASETS_:VAR1.entitytypegraph(study_stable_id, stable_id),
  PRIMARY KEY (dataset_id, entity_stable_id, stable_id)
);

GRANT INSERT, SELECT, UPDATE, DELETE ON VDI_DATASETS_:VAR1.Variable TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.Variable TO gus_r;

----------------------------------------------------------------------

-- Used by the WDK UserDataset record and site search
CREATE TABLE VDI_DATASETS_:VAR1.VariableCategoricalValue
(
    stable_id text NOT NULL,
    study_stable_id character varying(255) NOT NULL, 
    entity_stable_id text NOT NULL,
    dataset_id text NOT NULL,
    value text NOT NULL,
  FOREIGN KEY (dataset_id) REFERENCES VDI_DATASETS_:VAR1.study(user_dataset_id),
  FOREIGN KEY (study_stable_id, entity_stable_id) REFERENCES VDI_DATASETS_:VAR1.entitytypegraph(study_stable_id, stable_id)
);

CREATE INDEX vcv_ix_1 ON VDI_DATASETS_:VAR1.VariableCategoricalValue(dataset_id, entity_stable_id, stable_id);

GRANT INSERT, SELECT, UPDATE, DELETE ON VDI_DATASETS_:VAR1.VariableCategoricalValue TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.VariableCategoricalValue TO gus_r;


----------------------------------------------------------------------------------

-- union of all dataset-specific attributegraph tables.  needed for queries in the model.
CREATE TABLE vdi_datasets_:VAR1.ud_attributegraph
(
    user_dataset_id text  NOT NULL,
    entity_stable_id text NOT NULL,
    bin_width_computed text,
    bin_width_override text,
    data_shape text,
    data_type text,
    definition text,
    display_name text,
    display_order numeric,
    display_range_max text,
    display_range_min text,
    display_type text,
    distinct_values_count numeric,
    has_study_dependent_vocabulary numeric,
    has_values numeric,
    hidden text,
    impute_zero numeric,
    is_featured numeric,
    is_merge_key numeric,
    is_multi_valued numeric,
    is_repeated numeric,
    is_temporal numeric,
    lower_quartile text,
    mean text,
    median text,
    parent_stable_id text,
    precision numeric,
    provider_label text,
    range_max text,
    range_min text,
    scale text,
    stable_id text NOT NULL,
    unit text,
    upper_quartile text,
    variable_spec_to_impute_zeroes_for text,
    vocabulary text,
    weighting_variable_spec text,
    FOREIGN KEY (user_dataset_id) REFERENCES VDI_CONTROL_:VAR1.DATASET(dataset_id),
    PRIMARY KEY (user_dataset_id, entity_stable_id, stable_id)
)

CREATE INDEX UD_attributegraph_idx ON VDI_DATASETS_:VAR1.ud_attributegraph(user_dataset_id, entity_stable_id, stable_id);

GRANT INSERT, SELECT, UPDATE, DELETE ON VDI_DATASETS_:VAR1.ud_attributegraph TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.ud_attributegraph TO gus_r;

-----------------------------------------------------------------------------------------

-- union of all dataset-specific attributevalue tables.  needed for queries in the model.
CREATE TABLE vdi_datasets_:VAR1.ud_attributevalue
(
    user_dataset_id text  NOT NULL,
    entity_stable_id text NOT NULL,
    attribute_stable_id text NOT NULL,
    string_value text,
    number_value numeric,
    date_value date,
    FOREIGN KEY (user_dataset_id) REFERENCES VDI_CONTROL_:VAR1.DATASET(dataset_id)
)

CREATE INDEX UD_attributevalue_idx ON VDI_DATASETS_:VAR1.ud_attributevalue(user_dataset_id, entity_stable_id, attribute_stable_id);

GRANT INSERT, SELECT, UPDATE, DELETE ON VDI_DATASETS_:VAR1.ud_attributevalue TO vdi_w;
GRANT SELECT ON VDI_DATASETS_:VAR1.ud_attributevalue TO gus_r;
