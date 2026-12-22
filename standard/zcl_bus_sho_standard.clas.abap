CLASS zcl_bus_sho_standard DEFINITION PUBLIC ABSTRACT CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bus_sho_reader.
  PROTECTED SECTION.
    " Implement all required business checks for the current user and exact scope.
    METHODS authorized ABSTRACT IMPORTING scope TYPE string RETURNING VALUE(ok) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bus_sho_standard IMPLEMENTATION.
  METHOD zif_bus_sho_reader~read_requirements.
    DATA row TYPE zif_bus_sho_reader=>ty_row.
    DATA batch TYPE zif_bus_sho_reader=>ty_rows.
    DATA unit TYPE string.
    CLEAR et_rows.
    ev_is_error = abap_true.
    SPLIT iv_scope AT ';' INTO TABLE DATA(keys).
    CHECK lines( keys ) = 2.
    DATA(key1) = keys[ 1 ].
    CHECK key1 IS NOT INITIAL AND strlen( key1 ) <= 4.
    DATA(key2) = keys[ 2 ].
    CHECK key2 IS NOT INITIAL AND strlen( key2 ) <= 40.
    CHECK authorized( iv_scope ) = abap_true.
    TRY.
        SELECT aufnr, bdter, bdmng, enmng, xfehl, meins FROM resb
          WHERE werks = @key1 AND matnr = @key2 AND xloek = @space AND kzear = @space AND aufnr <> @space
          INTO TABLE @DATA(records) UP TO 501 ROWS.
        CHECK lines( records ) <= 500.
        LOOP AT records INTO DATA(record).
          CLEAR row.
          MOVE-CORRESPONDING record TO row.
          IF sy-tabix = 1.
            unit = record-meins.
          ELSEIF unit <> record-meins.
            RETURN.
          ENDIF.
          APPEND row TO batch.
        ENDLOOP.
        et_rows = batch.
        CLEAR ev_is_error.
      CATCH cx_root.
        CLEAR et_rows.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
