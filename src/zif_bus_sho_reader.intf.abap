" Vendored from business-api (MIT). See LICENSES-THIRD-PARTY.txt.
INTERFACE zif_bus_sho_reader PUBLIC.
  TYPES: BEGIN OF ty_row,
           aufnr TYPE string,
           bdter TYPE d,
           bdmng TYPE p LENGTH 13 DECIMALS 3,
           enmng TYPE p LENGTH 13 DECIMALS 3,
           xfehl TYPE c LENGTH 1,
         END OF ty_row,
         ty_rows TYPE STANDARD TABLE OF ty_row WITH DEFAULT KEY.
  "! Read one previously authorized business scope.
  METHODS read_requirements
    IMPORTING iv_scope TYPE string
    EXPORTING et_rows TYPE ty_rows
              ev_is_error TYPE abap_bool.
ENDINTERFACE.
