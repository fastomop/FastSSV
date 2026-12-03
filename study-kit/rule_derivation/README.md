# Rule derivation

`omop_rules.json` is the pool of candidate rules returned by the language models in the expansion stage
(475 records; each has its stated logic, severity, tables and an example violation). Rule modules in the
`study1` release of FastSSV cite the candidates they derive from by identifier.

`prompt.txt` is the prompt used in the expansion stage (40 candidates per call).
