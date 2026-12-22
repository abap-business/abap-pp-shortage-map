# abap-pp-shortage-map

Allocate available component stock to open order requirements in due-date order and show shortages.

**[Try the browser demo](https://abap-business.github.io/app-pp-shortage-monitor/)** · [abap2UI5 app](https://github.com/abap-business/app-pp-shortage-monitor)

## Scope

Use one component, plant and unit. Exclude deleted or finally issued reservations. Allocate nonnegative available stock in date order with order number as a tie breaker. The recorded missing part flag is independent of this scenario. Excludes inbound supply and ATP logic.

## Use in ABAP

Install with abapGit. The portable core reads typed rows from `zif_bus_sho_reader`.
See [ABAP Unit examples](src/zcl_bus_sho.clas.testclasses.abap) for an executable fixture.

```abap
DATA(result) = zcl_bus_sho=>analyze(
  input = rows param = `80` option = `` ).
```

`param` is Available stock.
Check `result-error` first. The four output columns are Order / date / Open need / Short quantity / Recorded missing part.

## Data access

`zcl_bus_sho=>read` accepts a reader and an explicit scope. The vendored
`read_requirements` contract includes a memory implementation for tests.
The [optional Standard ABAP reader](standard/zcl_bus_sho_standard.clas.abap) is outside the abapGit source tree.
Import its class and XML separately for Standard ABAP 7.50+, subclass it and implement
`authorized` for the current user and the entire requested scope before use.
The key format is `plant;component` with internal SAP keys. It rejects extracts over 500 rows.
Check the mapping, release-specific fields, access policy and results on your SAP system.
The reader is syntax checked without a live SAP dictionary. For Cloud supply your own released data provider.

## Reproducible build

Run `npm ci` and `npm test` with Node.js 22. CI checks the portable code under
Standard, Cloud and 7.02 syntax settings, lints the Standard reader separately
and executes transpiled ABAP Unit tests. The build needs no private repository.

[Vendor manifest](.github/business-api.json) · [MIT notice](LICENSES-THIRD-PARTY.txt).
Maintainers can run `python3 scripts/vendor.py /path/to/business-api --check`
against the pinned checkout. Review an updated pin, regenerate without `--check`
and inspect the diff before testing.
