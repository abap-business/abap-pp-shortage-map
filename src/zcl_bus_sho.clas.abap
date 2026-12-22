CLASS zcl_bus_sho DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    TYPES ty_amount TYPE p LENGTH 15 DECIMALS 3.
    TYPES: BEGIN OF ty_item,
             a TYPE string,
             b TYPE string,
             c TYPE string,
             d TYPE string,
           END OF ty_item,
           ty_items TYPE STANDARD TABLE OF ty_item WITH DEFAULT KEY,
           BEGIN OF ty_result,
             summary TYPE string,
             items TYPE ty_items,
             error TYPE string,
           END OF ty_result.
    CLASS-METHODS read
      IMPORTING reader TYPE REF TO zif_bus_sho_reader scope TYPE string
                param TYPE string option TYPE string OPTIONAL
      RETURNING VALUE(result) TYPE ty_result.
    CLASS-METHODS analyze
      IMPORTING input TYPE zif_bus_sho_reader=>ty_rows param TYPE string option TYPE string OPTIONAL
      RETURNING VALUE(result) TYPE ty_result.
  PRIVATE SECTION.
    CLASS-METHODS valid_date IMPORTING day TYPE d RETURNING VALUE(ok) TYPE abap_bool.
    CLASS-METHODS numeric IMPORTING input TYPE string RETURNING VALUE(ok) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bus_sho IMPLEMENTATION.
  METHOD read.
    DATA rows TYPE zif_bus_sho_reader=>ty_rows.
    DATA failed TYPE abap_bool.
    IF reader IS NOT BOUND OR scope IS INITIAL.
      result-error = 'Supply a reader and an authorized scope.'.
      RETURN.
    ENDIF.
    reader->read_requirements( EXPORTING iv_scope = scope IMPORTING et_rows = rows ev_is_error = failed ).
    IF failed = abap_true.
      result-error = 'Could not load the requested scope.'.
      RETURN.
    ENDIF.
    result = analyze( input = rows param = param option = option ).
  ENDMETHOD.

  METHOD analyze.
    DATA rows TYPE zif_bus_sho_reader=>ty_rows.
    DATA row TYPE zif_bus_sho_reader=>ty_row.
    DATA out TYPE ty_item.
    IF param IS INITIAL.
      result-error = 'Enter Available stock.'.
      RETURN.
    ENDIF.
    rows = input.
    IF rows IS INITIAL.
      result-error = 'Supply at least one source row.'.
      RETURN.
    ENDIF.
    LOOP AT rows INTO row.
      IF row-aufnr IS INITIAL.
        result-error = 'Check AUFNR in the input rows.'.
        RETURN.
      ENDIF.
      IF valid_date( row-bdter ) = abap_false.
        result-error = 'Check BDTER in the input rows.'.
        RETURN.
      ENDIF.
      IF row-bdmng < 0.
        result-error = 'Check BDMNG in the input rows.'.
        RETURN.
      ENDIF.
      IF row-enmng < 0.
        result-error = 'Check ENMNG in the input rows.'.
        RETURN.
      ENDIF.
    ENDLOOP.

    DATA stock TYPE ty_amount.
    DATA need TYPE ty_amount.
    DATA shortage TYPE ty_amount.
    DATA short_orders TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    DATA total TYPE ty_amount.
    IF numeric( param ) = abap_false.
      result-error = 'Use a nonnegative stock quantity with up to three decimals.'.
      RETURN.
    ENDIF.
    stock = param.
    SORT rows STABLE BY bdter aufnr.
    LOOP AT rows INTO row.
      need = row-bdmng - row-enmng.
      CHECK need > 0.
      CLEAR shortage.
      IF need > stock.
        shortage = need - stock.
        CLEAR stock.
        INSERT row-aufnr INTO TABLE short_orders.
        total = total + shortage.
      ELSE.
        stock = stock - need.
      ENDIF.
      out-a = |{ row-aufnr } / { row-bdter DATE = ISO }|.
      out-b = |{ need }|.
      out-c = |{ shortage }|.
      IF row-xfehl = 'X'.
        out-d = 'Flagged'.
      ELSE.
        out-d = 'Not flagged'.
      ENDIF.
      APPEND out TO result-items.
    ENDLOOP.
    result-summary = |Orders short: { lines( short_orders ) } / Short quantity: { total } / Available: { stock }|.
  ENDMETHOD.
  METHOD valid_date.
    DATA days TYPE i.
    DATA year TYPE i.
    CHECK day CO '0123456789' AND day(4) <> '0000'.
    year = day(4).
    CASE day+4(2).
      WHEN '01' OR '03' OR '05' OR '07' OR '08' OR '10' OR '12'.
        days = 31.
      WHEN '04' OR '06' OR '09' OR '11'.
        days = 30.
      WHEN '02'.
        days = 28.
        IF year MOD 400 = 0 OR ( year MOD 4 = 0 AND year MOD 100 <> 0 ).
          days = 29.
        ENDIF.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    IF day+6(2) >= '01' AND day+6(2) <= days.
      ok = abap_true.
    ENDIF.
  ENDMETHOD.
  METHOD numeric.
    FIND REGEX '^[0-9]{1,12}([.][0-9]{1,3})?$' IN input.
    IF sy-subrc = 0.
      ok = abap_true.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
