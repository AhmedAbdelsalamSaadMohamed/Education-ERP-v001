# Sequences

Primary keys use Oracle 19c identity columns. Oracle creates and owns their internal
`ISEQ$$_...` sequences; application code must use `INSERT ... RETURNING ... INTO`
and must never reference those internal sequence names. No custom sequence is needed.
