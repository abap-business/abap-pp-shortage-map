" Vendored from business-api (MIT). See LICENSES-THIRD-PARTY.txt.
CLASS zcl_bus_sho_memory DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bus_sho_reader.
    DATA scope TYPE string.
    DATA rows TYPE zif_bus_sho_reader=>ty_rows.
ENDCLASS.

CLASS zcl_bus_sho_memory IMPLEMENTATION.
  METHOD zif_bus_sho_reader~read_requirements.
    CLEAR et_rows.
    ev_is_error = abap_true.
    CHECK iv_scope IS NOT INITIAL AND iv_scope = scope.
    et_rows = rows.
    CLEAR ev_is_error.
  ENDMETHOD.
ENDCLASS.
