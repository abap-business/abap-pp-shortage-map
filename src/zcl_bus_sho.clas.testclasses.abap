CLASS ltcl_test DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA reader TYPE REF TO zcl_bus_sho_memory.
    METHODS setup.
    METHODS evidence FOR TESTING.
    METHODS example FOR TESTING.
    METHODS changed_input FOR TESTING.
    METHODS wrong_scope FOR TESTING.
    METHODS invalid_input FOR TESTING.
ENDCLASS.

CLASS ltcl_test IMPLEMENTATION.
  METHOD setup.
    DATA row TYPE zif_bus_sho_reader=>ty_row.
    CREATE OBJECT reader.
    reader->scope = 'EXAMPLE'.
    CLEAR row.
    row-aufnr = '100001'.
    row-bdter = '20260610'.
    row-bdmng = '60'.
    row-enmng = '10'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-aufnr = '100002'.
    row-bdter = '20260612'.
    row-bdmng = '50'.
    row-enmng = '0'.
    row-xfehl = 'X'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-aufnr = '100003'.
    row-bdter = '20260616'.
    row-bdmng = '25'.
    row-enmng = '0'.
    row-xfehl = 'X'.
    APPEND row TO reader->rows.
  ENDMETHOD.
  METHOD evidence.
    DATA r TYPE zcl_bus_sho=>ty_result.
    DATA item TYPE zcl_bus_sho=>ty_item.
    DATA row TYPE zif_bus_sho_reader=>ty_row.

    r = zcl_bus_sho=>analyze( input = reader->rows param = '80' option = '' ).
    cl_abap_unit_assert=>assert_initial( r-error ).
    READ TABLE r-items INDEX 2 INTO item.
    cl_abap_unit_assert=>assert_char_cp( act = item-c exp = '20*' ).
    READ TABLE r-items INDEX 3 INTO item.
    cl_abap_unit_assert=>assert_char_cp( act = item-c exp = '25*' ).
  ENDMETHOD.
  METHOD example.
    DATA r TYPE zcl_bus_sho=>ty_result.
    r = zcl_bus_sho=>read( reader = reader scope = 'EXAMPLE' param = '80' option = '' ).
    cl_abap_unit_assert=>assert_initial( r-error ).
    cl_abap_unit_assert=>assert_char_cp( act = r-summary exp = 'Orders short: 2*' ).
    cl_abap_unit_assert=>assert_not_initial( r-items ).
  ENDMETHOD.
  METHOD changed_input.
    DATA r TYPE zcl_bus_sho=>ty_result.
    r = zcl_bus_sho=>analyze( input = reader->rows param = '120' option = '' ).
    cl_abap_unit_assert=>assert_initial( r-error ).
    cl_abap_unit_assert=>assert_char_cp( act = r-summary exp = 'Orders short: 1*' ).
  ENDMETHOD.
  METHOD wrong_scope.
    DATA r TYPE zcl_bus_sho=>ty_result.
    r = zcl_bus_sho=>read( reader = reader scope = 'OTHER' param = '80' option = '' ).
    cl_abap_unit_assert=>assert_not_initial( r-error ).
    cl_abap_unit_assert=>assert_initial( r-items ).
  ENDMETHOD.
  METHOD invalid_input.
    DATA r TYPE zcl_bus_sho=>ty_result.
    r = zcl_bus_sho=>analyze( input = reader->rows param = `` option = '' ).
    cl_abap_unit_assert=>assert_not_initial( r-error ).
    cl_abap_unit_assert=>assert_initial( r-items ).
  ENDMETHOD.
ENDCLASS.
