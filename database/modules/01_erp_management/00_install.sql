-- Run from this module directory with SQLcl or SQL*Plus as the schema owner.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET DEFINE OFF
SET SERVEROUTPUT ON

PROMPT [1/7] Creating ERP_ tables and inline constraints...
@@tables/01_erp_tables.sql

PROMPT [2/7] Creating indexes...
@@indexes/02_erp_indexes.sql

PROMPT [3/7] Creating ERP_MANAGEMENT_PKG specification and body...
@@packages/03_erp_management_pkg.pks
@@packages/03_erp_management_pkg.pkb

PROMPT [4/7] Creating metadata and lifecycle triggers...
@@triggers/04_erp_triggers.sql

PROMPT [5/7] Creating reporting and integration views...
@@views/04_erp_views.sql

PROMPT [6/7] Loading stable reference data...
@@seed/05_erp_seed.sql

PROMPT [7/7] Validating installed objects...
@@99_validate.sql

COMMIT;
PROMPT ERP Management schema installed successfully.
