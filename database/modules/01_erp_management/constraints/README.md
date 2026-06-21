# Constraints

ERP Management constraints are declared inline in `tables/01_erp_tables.sql` so a
table can never exist temporarily without its primary, foreign, unique, and check
rules. All 121 explicitly named constraints use the `ERP_` prefix.
