" @keywords density cozy compact touch scanner handheld tablet set_content_density
" @summary Switches the whole page between compact and cozy content density from the backend - cozy gives buttons, inputs and table rows the touch size a handheld scanner or a tablet needs.
"! Needs abap2UI5 newer than 1.152.0 - cs_event-set_content_density is
"! appended to z2ui5_if_client after that release; on an older framework
"! the class does not activate (unknown component of cs_event).
CLASS /z2ui5/cl_smp_app_548 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_item,
        material TYPE string,
        bin      TYPE string,
        quantity TYPE string,
      END OF ty_s_item.
    DATA t_items TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    DATA density  TYPE string.
    DATA material TYPE string.
    DATA quantity TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS model_init.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_548 IMPLEMENTATION.


  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE string_table.
      DATA temp3 TYPE string_table.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.

      model_init( ).
      view_display( ).
      CLEAR temp1.
      INSERT density INTO TABLE temp1.
      client->follow_up_action( val = client->cs_event-set_content_density t_arg = temp1 ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( `DENSITY` ) IS NOT INITIAL.
      CLEAR temp3.
      INSERT density INTO TABLE temp3.
      client->follow_up_action( val = client->cs_event-set_content_density t_arg = temp3 ).

    ELSEIF client->check_on_event( `BOOK` ) IS NOT INITIAL.
      client->message_toast_display( |{ quantity } x { material } booked| ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).
    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Device - Content Density, Cozy for Touch and Scanners`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Switch between Compact and Cozy: the set_content_density front-end action sets the size UI5 ` &&
                   `gives every control of the page - the form, the table, the buttons and the popups.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMarginBegin sapUiSmallMarginEnd`
        )->tag( `Text`
            )->a( n = `text` v = `The page starts compact, the size for mouse and keyboard. Use cozy on touch devices - a handheld ` &&
                     `scanner, a tablet - where buttons, fields and rows must be big enough for a finger. An app for them ` &&
                     `asks for cozy when it starts, and the page keeps it until an app sets another density.`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey`     v = client->_bind( density )
            )->a( n = `selectionChange` v = client->_event( `DENSITY` )
            )->a( n = `class`           v = `sapUiSmallMarginTop`
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `compact`
                    )->a( n = `text` v = `Compact`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = `cozy`
                    )->a( n = `text` v = `Cozy` ).

    page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Goods Receipt`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
            )->tag( `Label`
                )->a( n = `text` v = `Material`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( material )
            )->tag( `Label`
                )->a( n = `text` v = `Quantity`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( quantity )
            )->tag( `Button`
                )->a( n = `text`  v = `Book`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `BOOK` ) ).

    page->ele( `Table`
        )->a( n = `items` v = client->_bind( t_items )
        )->ele( `headerToolbar`
            )->ele( `OverflowToolbar`
                )->tag( `Title`
                    )->a( n = `text` v = `Open Items`
            )->end(
        )->end(
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Material`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Bin`
            )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text` v = `Quantity`
            )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->ele( `cells`
                    )->tag( `Text`
                        )->a( n = `text` v = `{MATERIAL}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{BIN}`
                    )->tag( `Text`
                        )->a( n = `text` v = `{QUANTITY}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD model_init.
    DATA temp5 LIKE t_items.
    DATA temp6 LIKE LINE OF temp5.

    density  = `compact`.
    material = `MAT-1000`.
    quantity = `5`.
    CLEAR temp5.
    temp6-material = `MAT-1000`.
    temp6-bin = `A-01-02`.
    temp6-quantity = `5`.
    INSERT temp6 INTO TABLE temp5.
    temp6-material = `MAT-2000`.
    temp6-bin = `B-03-01`.
    temp6-quantity = `12`.
    INSERT temp6 INTO TABLE temp5.
    temp6-material = `MAT-3000`.
    temp6-bin = `C-02-04`.
    temp6-quantity = `1`.
    INSERT temp6 INTO TABLE temp5.
    t_items  = temp5.

  ENDMETHOD.
ENDCLASS.
