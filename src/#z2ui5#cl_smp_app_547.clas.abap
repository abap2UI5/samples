" @keywords large table paging pages page buttons first previous next last offset skip top up to rows link grid table lazy loading odata server sort server filter search 10000 rows
" @summary 10,000 orders in a sap.ui.table.Table that holds one page of 100: the toolbar turns the pages, and the search and the sort buttons read the first page of the new result - the app pages, with ordinary events.
CLASS /z2ui5/cl_smp_app_547 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_order,
        id       TYPE i,
        customer TYPE string,
        city     TYPE string,
        status   TYPE string,
        amount   TYPE p LENGTH 10 DECIMALS 2,
        created  TYPE d,
      END OF ty_s_order.
    TYPES ty_t_order TYPE STANDARD TABLE OF ty_s_order WITH EMPTY KEY.

    "! the page shown - exactly what the grid holds
    DATA t_order TYPE ty_t_order.
    "! how many rows the search lets through
    DATA total TYPE i.
    "! the page shown and the pages there are, as the toolbar says it
    DATA page_text TYPE string.
    "! whether there is a page before and a page after the one shown
    DATA has_previous TYPE abap_bool.
    DATA has_next TYPE abap_bool.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    "! the "database": 10,000 rows - in a real app a SELECT reads pages of a table
    DATA t_db TYPE ty_t_order.
    "! the search and the sort asked for last, and the page shown
    DATA search TYPE string.
    DATA sort TYPE string.
    DATA page_number TYPE i.

    METHODS view_display.
    METHODS on_open.
    METHODS on_page.
    METHODS on_search.
    METHODS on_sort.
    METHODS model_init.
    "! the page shown, in the search and the order asked for - a SELECT ...
    "! WHERE ... ORDER BY ... OFFSET ( page - 1 ) * 100 UP TO 100 ROWS
    METHODS load.
    METHODS check_match
      IMPORTING
        s_order       TYPE ty_s_order
      RETURNING
        VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_547 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      model_init( ).
      " the app's own order: the newest first
      sort = `CREATED`.
      page_number = 1.
      load( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( `PAGE` ).
      on_page( ).
    ELSEIF client->check_on_event( `SEARCH` ).
      on_search( ).
    ELSEIF client->check_on_event( `SORT` ).
      on_sort( ).
    ELSEIF client->check_on_event( `OPEN` ).
      on_open( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:table`  v = `sap.ui.table` ).
    DATA(page) = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Grid Table - 10,000 Rows in Pages, Search and Sort on Server`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `The grid is bound to t_order, which holds one page of the 10,000 orders: 100 rows, the ` &&
                   `newest first. The buttons of the toolbar are ordinary events - the app reads the page asked for, ` &&
                   `and the first page of the new result when the search or a sort button changes it, like a SELECT ` &&
                   `with WHERE, ORDER BY, OFFSET and UP TO n ROWS. The last page is one press away, and the browser ` &&
                   `never holds more than 100 rows. An order number opens the row of t_order with that index.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    DATA(table) = page->ele( n = `Table` ns = `table`
        )->a( n = `rows`            v = client->_bind( t_order )
        )->a( n = `selectionMode`   v = `None`
        )->a( n = `visibleRowCount` v = `15`
        )->a( n = `class`           v = `sapUiSmallMarginBeginEnd` ).

    table->ele( n = `extension` ns = `table`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text` v = `Orders`
            )->tag( `ObjectNumber`
                )->a( n = `number` v = client->_bind( total )
                )->a( n = `unit`   v = `rows`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `icon`    v = `sap-icon://close-command-field`
                )->a( n = `tooltip` v = `First Page`
                )->a( n = `enabled` v = client->_bind( has_previous )
                )->a( n = `press`   v = client->_event( val = `PAGE`
                                                        arg = `FIRST` )
            )->tag( `Button`
                )->a( n = `icon`    v = `sap-icon://navigation-left-arrow`
                )->a( n = `tooltip` v = `Previous Page`
                )->a( n = `enabled` v = client->_bind( has_previous )
                )->a( n = `press`   v = client->_event( val = `PAGE`
                                                        arg = `PREVIOUS` )
            )->tag( `Text`
                )->a( n = `text` v = client->_bind( page_text )
            )->tag( `Button`
                )->a( n = `icon`    v = `sap-icon://navigation-right-arrow`
                )->a( n = `tooltip` v = `Next Page`
                )->a( n = `enabled` v = client->_bind( has_next )
                )->a( n = `press`   v = client->_event( val = `PAGE`
                                                        arg = `NEXT` )
            )->tag( `Button`
                )->a( n = `icon`    v = `sap-icon://open-command-field`
                )->a( n = `tooltip` v = `Last Page`
                )->a( n = `enabled` v = client->_bind( has_next )
                )->a( n = `press`   v = client->_event( val = `PAGE`
                                                        arg = `LAST` )
            )->tag( `ToolbarSpacer`
            )->tag( `SearchField`
                )->a( n = `width`       v = `16rem`
                )->a( n = `placeholder` v = `Search customer or city`
                )->a( n = `search`      v = client->_event( val = `SEARCH`
                                                            arg = `${$parameters>/query}` )
            )->tag( `Button`
                )->a( n = `text`  v = `Newest First`
                )->a( n = `press` v = client->_event( val = `SORT`
                                                      arg = `CREATED` )
            )->tag( `Button`
                )->a( n = `text`  v = `Highest Amount First`
                )->a( n = `press` v = client->_event( val = `SORT`
                                                      arg = `AMOUNT` ) ).

    " no sortProperty and no filterProperty: a column menu would sort and
    " filter the page the browser holds - the app does it over all rows
    DATA(columns) = table->ele( n = `columns` ns = `table` ).

    columns->ele( n = `Column` ns = `table`
        )->a( n = `width`          v = `6rem`
        )->tag( `Label`
            )->a( n = `text` v = `Order`
        )->ele( n = `template` ns = `table`
            )->tag( `Link`
                )->a( n = `text`  v = `{ID}`
                )->a( n = `press` v = client->_event( val = `OPEN`
                                                      arg = `$event.getSource().getBindingContext().getPath().split('/').pop()` ) ).

    columns->ele( n = `Column` ns = `table`
        )->tag( `Label`
            )->a( n = `text` v = `Customer`
        )->ele( n = `template` ns = `table`
            )->tag( `Text`
                )->a( n = `text`     v = `{CUSTOMER}`
                )->a( n = `wrapping` b = abap_false ).

    columns->ele( n = `Column` ns = `table`
        )->tag( `Label`
            )->a( n = `text` v = `City`
        )->ele( n = `template` ns = `table`
            )->tag( `Text`
                )->a( n = `text` v = `{CITY}` ).

    columns->ele( n = `Column` ns = `table`
        )->tag( `Label`
            )->a( n = `text` v = `Status`
        )->ele( n = `template` ns = `table`
            )->tag( `Text`
                )->a( n = `text` v = `{STATUS}` ).

    columns->ele( n = `Column` ns = `table`
        )->a( n = `hAlign`       v = `End`
        )->tag( `Label`
            )->a( n = `text` v = `Amount (EUR)`
        )->ele( n = `template` ns = `table`
            )->tag( `Text`
                )->a( n = `text` v = `{AMOUNT}` ).

    columns->ele( n = `Column` ns = `table`
        )->tag( `Label`
            )->a( n = `text` v = `Created`
        )->ele( n = `template` ns = `table`
            )->tag( `Text`
                )->a( n = `text` v = `{CREATED}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_page.

    " the last page is known only once the rows are counted - load( ) brings
    " a page past the end back to it
    CASE client->get_event_arg( ).
      WHEN `FIRST`.
        page_number = 1.
      WHEN `PREVIOUS`.
        page_number = page_number - 1.
      WHEN `NEXT`.
        page_number = page_number + 1.
      WHEN `LAST`.
        page_number = 10000.
    ENDCASE.
    load( ).

  ENDMETHOD.


  METHOD on_search.

    " a new search: the first page of the new result
    search = client->get_event_arg( ).
    page_number = 1.
    load( ).

  ENDMETHOD.


  METHOD on_sort.

    " a new order: the first page in it
    sort = client->get_event_arg( ).
    page_number = 1.
    load( ).

  ENDMETHOD.


  METHOD load.

    DATA t_hit TYPE ty_t_order.

    " WHERE: the search
    LOOP AT t_db INTO DATA(s_db).
      IF check_match( s_db ) = abap_true.
        INSERT s_db INTO TABLE t_hit.
      ENDIF.
    ENDLOOP.
    total = lines( t_hit ).

    " ORDER BY: the sort button pressed last
    CASE sort.
      WHEN `CREATED`.
        SORT t_hit BY created DESCENDING.
      WHEN `AMOUNT`.
        SORT t_hit BY amount DESCENDING.
    ENDCASE.

    " OFFSET ( page - 1 ) * 100 UP TO 100 ROWS
    DATA(pages) = nmax( val1 = 1
                        val2 = ( total + 99 ) DIV 100 ).
    page_number = nmin( val1 = pages
                        val2 = nmax( val1 = 1
                                     val2 = page_number ) ).
    DATA(from) = ( page_number - 1 ) * 100 + 1.
    t_order = VALUE #( ).
    LOOP AT t_hit INTO s_db FROM from TO from + 99.
      INSERT s_db INTO TABLE t_order.
    ENDLOOP.

    page_text    = |Page { page_number } of { pages }|.
    has_previous = xsdbool( page_number > 1 ).
    has_next     = xsdbool( page_number < pages ).

  ENDMETHOD.


  METHOD check_match.

    " the search field: the customer or the city contains the query
    DATA(query) = to_upper( search ).
    result = xsdbool( query IS INITIAL
                      OR to_upper( s_order-customer ) CS query
                      OR to_upper( s_order-city ) CS query ).

  ENDMETHOD.


  METHOD on_open.

    " the link names the row as the grid shows it - and t_order IS the
    " page the grid shows, so the position is the row
    DATA(position) = CONV i( client->get_event_arg( ) ) + 1.
    IF position > lines( t_order ).
      RETURN.
    ENDIF.

    DATA(s_order) = t_order[ position ].
    client->message_box_display( |Order { s_order-id }: { s_order-customer }, { s_order-city }, | &&
                                 |{ s_order-status }, { s_order-amount } EUR.| ).

  ENDMETHOD.


  METHOD model_init.

    DATA(t_customer) = VALUE string_table( ( `Adler GmbH` ) ( `Berger AG` ) ( `Calder Ltd` ) ( `Dumont SA` ) ( `Eriksen AB` )
                                           ( `Ferrari Srl` ) ( `Garcia SL` ) ( `Hansen A/S` ) ( `Ivanov OOO` ) ( `Jansen BV` ) ).
    DATA(t_city) = VALUE string_table( ( `Berlin` ) ( `Zurich` ) ( `London` ) ( `Paris` ) ( `Stockholm` )
                                       ( `Milan` ) ( `Madrid` ) ( `Copenhagen` ) ( `Vienna` ) ( `Amsterdam` ) ).
    DATA(t_status) = VALUE string_table( ( `New` ) ( `In Process` ) ( `Shipped` ) ( `Delivered` ) ).
    DATA(start) = CONV d( `20250101` ).

    DO 10000 TIMES.
      DATA(index) = sy-index.
      INSERT VALUE #( id       = index
                      customer = t_customer[ ( ( index * 7 ) MOD 10 ) + 1 ]
                      city     = t_city[ ( ( index * 3 ) MOD 10 ) + 1 ]
                      status   = t_status[ ( index MOD 4 ) + 1 ]
                      amount   = ( ( index * 6151 ) MOD 500000 ) / 100
                      created  = start + ( ( index * 13 ) MOD 365 ) ) INTO TABLE t_db.
    ENDDO.

  ENDMETHOD.

ENDCLASS.
