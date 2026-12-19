" @keywords large table paging more button load more page offset skip top up to rows row press details lazy loading odata server sort server filter search 10000 rows selection
" @summary 10,000 products in a sap.m.Table that holds only the rows loaded: a More button appends the next 200, and the search and the sort buttons read the first 200 of the new result - the app pages, with ordinary events.
CLASS /z2ui5/cl_smp_app_546 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_product,
        id       TYPE i,
        name     TYPE string,
        category TYPE string,
        price    TYPE p LENGTH 10 DECIMALS 2,
        stock    TYPE i,
        selected TYPE abap_bool,
      END OF ty_s_product.
    TYPES ty_t_product TYPE STANDARD TABLE OF ty_s_product WITH DEFAULT KEY.

    "! the rows loaded so far - exactly what the browser shows
    DATA t_product TYPE ty_t_product.
    "! how many rows the search lets through
    DATA total TYPE i.
    "! whether there are rows the table does not hold yet - the More button
    DATA more TYPE abap_bool.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    "! the "database": 10,000 rows - in a real app a SELECT reads pages of a table
    DATA t_db TYPE ty_t_product.
    "! the search and the sort asked for last
    DATA search TYPE string.
    DATA sort TYPE string.

    METHODS view_display.
    METHODS on_order.
    METHODS on_details.
    METHODS on_more.
    METHODS on_search.
    METHODS on_sort.
    METHODS model_init.
    "! rows skip + 1 to skip + top in the order and the search asked for -
    "! a SELECT ... ORDER BY ... WHERE ... OFFSET skip UP TO top ROWS
    METHODS load
      IMPORTING
        skip TYPE i
        top  TYPE i.
    "! the ticked checkboxes of the loaded rows back into the database rows
    METHODS selection_save.
    METHODS check_match
      IMPORTING
        s_product     TYPE ty_s_product
      RETURNING
        VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_546 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      load( skip = 0
            top  = 200 ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( `MORE` ) IS NOT INITIAL.
      on_more( ).
    ELSEIF client->check_on_event( `SEARCH` ) IS NOT INITIAL.
      on_search( ).
    ELSEIF client->check_on_event( `SORT` ) IS NOT INITIAL.
      on_sort( ).
    ELSEIF client->check_on_event( `ORDER` ) IS NOT INITIAL.
      on_order( ).
    ELSEIF client->check_on_event( `DETAILS` ) IS NOT INITIAL.
      on_details( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc` ).
    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Table - 10,000 Rows, More on Demand, Server Search and Sort`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `The table is bound to t_product, which holds 200 of the 10,000 products - the rows ` &&
                   `the app has loaded. More is an ordinary event: the app appends the next 200. The search and the ` &&
                   `sort buttons are events too: the app reads the first 200 of the new result, like a SELECT with ` &&
                   `WHERE, ORDER BY, OFFSET and UP TO n ROWS. A pressed row is the row of t_product with that index. ` &&
                   `Tick some products and order them.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    table = page->ele( `Table`
        )->a( n = `id`               v = `products`
        )->a( n = `items`            v = client->_bind( t_product )
        " growing only lifts the 100 rows a list binding shows; the threshold
        " is above what the app loads, so the table has no More of its own
        )->a( n = `growing`          v = `true`
        )->a( n = `growingThreshold` v = `10000`
        )->a( n = `class`            v = `sapUiSmallMarginBeginEnd` ).

    table->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Products`
            )->tag( `ObjectNumber`
                )->a( n = `number` v = client->_bind( total )
                )->a( n = `unit`   v = `rows`
            )->tag( `ToolbarSpacer`
            )->tag( `SearchField`
                )->a( n = `width`       v = `16rem`
                )->a( n = `placeholder` v = `Search the name`
                )->a( n = `search`      v = client->_event( val = `SEARCH`
                                                            arg = `${$parameters>/query}` )
            )->tag( `Button`
                )->a( n = `text`  v = `Cheapest First`
                )->a( n = `icon`  v = `sap-icon://sort-ascending`
                )->a( n = `press` v = client->_event( val = `SORT`
                                                      arg = `ASCENDING` )
            )->tag( `Button`
                )->a( n = `text`  v = `Most Expensive First`
                )->a( n = `icon`  v = `sap-icon://sort-descending`
                )->a( n = `press` v = client->_event( val = `SORT`
                                                      arg = `DESCENDING` ) ).

    table->ele( `columns`
        )->ele( `Column`
            )->a( n = `width` v = `4rem`
            )->tag( `Text`
                )->a( n = `text` v = `Order`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Product`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text` v = `Category`
        )->end(
        )->ele( `Column`
            )->a( n = `hAlign` v = `End`
            )->tag( `Text`
                )->a( n = `text` v = `Price`
        )->end(
        )->ele( `Column`
            )->a( n = `hAlign` v = `End`
            )->tag( `Text`
                )->a( n = `text` v = `Stock` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->a( n = `type`  v = `Active`
            )->a( n = `press` v = client->_event( val = `DETAILS`
                                                  arg = `$event.getSource().getBindingContext().getPath().split('/').pop()` )
            )->ele( `cells`
                )->tag( `CheckBox`
                    )->a( n = `selected` v = `{SELECTED}`
                )->tag( `Text`
                    )->a( n = `text` v = `{NAME}`
                )->tag( `Text`
                    )->a( n = `text` v = `{CATEGORY}`
                )->tag( `ObjectNumber`
                    )->a( n = `number` v = `{PRICE}`
                    )->a( n = `unit`   v = `EUR`
                )->tag( `Text`
                    )->a( n = `text` v = `{STOCK}` ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `Button`
                )->a( n = `text`    v = `More`
                )->a( n = `icon`    v = `sap-icon://add`
                )->a( n = `enabled` v = client->_bind( more )
                )->a( n = `press`   v = client->_event( `MORE` )
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = `Order Ticked Products`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `ORDER` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_more.

    " the next 200 rows of the result there is
    selection_save( ).
    load( skip = lines( t_product )
          top  = 200 ).

  ENDMETHOD.


  METHOD on_search.

    " a new search: the first rows of the new result
    selection_save( ).
    search = client->get_event_arg( ).
    load( skip = 0
          top  = 200 ).

  ENDMETHOD.


  METHOD on_sort.

    " a new order: the first rows in it
    selection_save( ).
    sort = client->get_event_arg( ).
    load( skip = 0
          top  = 200 ).

  ENDMETHOD.


  METHOD load.

    DATA t_hit TYPE ty_t_product.

    " WHERE: the search
    DATA s_db LIKE LINE OF t_db.
      DATA temp1 TYPE /z2ui5/cl_smp_app_546=>ty_t_product.
    DATA temp2 TYPE xsdboolean.
    LOOP AT t_db INTO s_db.
      IF check_match( s_db ) = abap_true.
        INSERT s_db INTO TABLE t_hit.
      ENDIF.
    ENDLOOP.
    total = lines( t_hit ).

    " ORDER BY: the sort button pressed last
    CASE sort.
      WHEN `ASCENDING`.
        SORT t_hit BY price ASCENDING.
      WHEN `DESCENDING`.
        SORT t_hit BY price DESCENDING.
    ENDCASE.

    " OFFSET skip UP TO top ROWS
    IF skip = 0.
      CLEAR temp1.
      t_product = temp1.
    ENDIF.
    LOOP AT t_hit INTO s_db FROM skip + 1.
      IF lines( t_product ) >= skip + top.
        EXIT.
      ENDIF.
      INSERT s_db INTO TABLE t_product.
    ENDLOOP.
    temp2 = boolc( lines( t_product ) < total ).
    more = temp2.

  ENDMETHOD.


  METHOD check_match.

    " the search field: the name contains the query
    DATA temp3 TYPE xsdboolean.
    temp3 = boolc( search IS INITIAL OR to_upper( s_product-name ) CS to_upper( search ) ).
    result = temp3.

  ENDMETHOD.


  METHOD selection_save.

    " the database row of a product is its id - the rows were built that way
    DATA s_product LIKE LINE OF t_product.
      FIELD-SYMBOLS <temp2> LIKE LINE OF t_db.
      DATA temp3 LIKE sy-tabix.
    LOOP AT t_product INTO s_product.
      temp3 = sy-tabix.
      READ TABLE t_db INDEX s_product-id ASSIGNING <temp2>.
      sy-tabix = temp3.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp2>-selected = s_product-selected.
    ENDLOOP.

  ENDMETHOD.


  METHOD on_details.

    " the event names the row as the browser shows it - and t_product IS
    " what the browser shows, so the position is the row
    DATA temp4 TYPE i.
    DATA position TYPE i.
    DATA s_product LIKE LINE OF t_product.
    FIELD-SYMBOLS <temp1> LIKE LINE OF t_product.
    DATA temp2 LIKE sy-tabix.
    temp4 = client->get_event_arg( ).
    position = temp4 + 1.
    IF position > lines( t_product ).
      RETURN.
    ENDIF.

    temp2 = sy-tabix.
    READ TABLE t_product INDEX position ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    s_product = <temp1>.
    client->message_box_display( |{ s_product-name } - row { position } of the list: | &&
                                 |{ s_product-category }, { s_product-price } EUR, { s_product-stock } in stock.| ).

  ENDMETHOD.


  METHOD on_order.

    " the checkboxes of the loaded rows are saved into the database rows
    " each time the app loads others - so the order runs over every row
    " the user ticked, whatever the search and the sort showed since
    DATA count TYPE i.
    DATA amount TYPE p LENGTH 15 DECIMALS 2.
    DATA s_product LIKE LINE OF t_db.
    selection_save( ).
    LOOP AT t_db INTO s_product WHERE selected = abap_true.
      count = count + 1.
      amount = amount + s_product-price.
    ENDLOOP.

    IF count = 0.
      client->message_toast_display( `Tick a product first.` ).
      RETURN.
    ENDIF.
    client->message_box_display( |{ count } product(s) ordered, { amount } EUR in total.| ).

  ENDMETHOD.


  METHOD model_init.

    DATA temp5 TYPE string_table.
    DATA t_adjective LIKE temp5.
    DATA temp7 TYPE string_table.
    DATA t_noun LIKE temp7.
    DATA temp9 TYPE string_table.
    DATA t_category LIKE temp9.
      DATA index LIKE sy-index.
      DATA temp11 TYPE /z2ui5/cl_smp_app_546=>ty_s_product.
      FIELD-SYMBOLS <temp3> LIKE LINE OF t_adjective.
      DATA temp4 LIKE sy-tabix.
      FIELD-SYMBOLS <temp1> LIKE LINE OF t_noun.
      DATA temp2 LIKE sy-tabix.
      FIELD-SYMBOLS <temp5> LIKE LINE OF t_category.
      DATA temp6 LIKE sy-tabix.
    CLEAR temp5.
    INSERT `Compact` INTO TABLE temp5.
    INSERT `Classic` INTO TABLE temp5.
    INSERT `Smart` INTO TABLE temp5.
    INSERT `Ultra` INTO TABLE temp5.
    INSERT `Eco` INTO TABLE temp5.
    INSERT `Pro` INTO TABLE temp5.
    INSERT `Mini` INTO TABLE temp5.
    INSERT `Rugged` INTO TABLE temp5.
    INSERT `Silent` INTO TABLE temp5.
    INSERT `Wireless` INTO TABLE temp5.
    t_adjective = temp5.
    CLEAR temp7.
    INSERT `Notebook` INTO TABLE temp7.
    INSERT `Monitor` INTO TABLE temp7.
    INSERT `Keyboard` INTO TABLE temp7.
    INSERT `Mouse` INTO TABLE temp7.
    INSERT `Printer` INTO TABLE temp7.
    INSERT `Headset` INTO TABLE temp7.
    INSERT `Router` INTO TABLE temp7.
    INSERT `Webcam` INTO TABLE temp7.
    INSERT `Speaker` INTO TABLE temp7.
    INSERT `Docking Station` INTO TABLE temp7.
    t_noun = temp7.
    CLEAR temp9.
    INSERT `Computers` INTO TABLE temp9.
    INSERT `Displays` INTO TABLE temp9.
    INSERT `Accessories` INTO TABLE temp9.
    INSERT `Office` INTO TABLE temp9.
    INSERT `Network` INTO TABLE temp9.
    t_category = temp9.

    DO 10000 TIMES.
      index = sy-index.
      CLEAR temp11.
      temp11-id = index.
      temp4 = sy-tabix.
      READ TABLE t_adjective INDEX ( index MOD 10 ) + 1 ASSIGNING <temp3>.
      sy-tabix = temp4.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp2 = sy-tabix.
      READ TABLE t_noun INDEX ( ( index DIV 10 ) MOD 10 ) + 1 ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp11-name = |{ <temp3> } { <temp1> } { index }|.
      temp6 = sy-tabix.
      READ TABLE t_category INDEX ( index MOD 5 ) + 1 ASSIGNING <temp5>.
      sy-tabix = temp6.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp11-category = <temp5>.
      temp11-price = ( ( index * 7919 ) MOD 100000 ) / 100.
      temp11-stock = ( index * 31 ) MOD 500.
      INSERT temp11 INTO TABLE t_db.
    ENDDO.

  ENDMETHOD.

ENDCLASS.
