" @keywords cursor set_focus selection position textfield s_focus read back enter
" @summary Sets the focus into an Input and selects its text, so the next keystroke overwrites rather than appends - and reads back where the cursor stands.
" @docs https://abap2ui5.github.io/docs/cookbook/browser_interaction/focus
CLASS /z2ui5/cl_smp_app_133 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA field_01 TYPE string.
    DATA field_02 TYPE string.
    DATA selstart TYPE string.
    DATA selend   TYPE string.
    DATA reported TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_133 IMPLEMENTATION.


  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE string_table.
      DATA focus TYPE /z2ui5/if_client=>ty_s_get-s_focus.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      field_01 = `this is a text`.
      field_02 = `this is another text`.
      selstart = `3`.
      selend   = `7`.
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( `BUTTON01` ) IS NOT INITIAL OR client->check_on_event( `BUTTON02` ) IS NOT INITIAL.

      CLEAR temp1.
      INSERT client->get_event( ) INTO TABLE temp1.
      INSERT selstart INTO TABLE temp1.
      INSERT selend INTO TABLE temp1.
      client->follow_up_action(
          val   = /z2ui5/if_client=>cs_event-set_focus
          t_arg = temp1 ).
      client->message_toast_display( |focus changed| ).

    ELSEIF client->check_on_event( `ENTER` ) IS NOT INITIAL.

      " the other direction: every round-trip reports the focused control and
      " the selection in it. Enter keeps the focus in the field, so this is
      " where the cursor stands - start and end are equal without a selection
      focus = client->get( )-s_focus.
      reported = |{ focus-id }: { focus-selection_start } to { focus-selection_end }|.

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
            )->a( n = `title`          v = `abap2UI5 - Focus - Set Focus and Select Text in an Input`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Press focus here beside a field: the set_focus front-end action moves the keyboard ` &&
                   `focus into that input and selects the characters between Selection start and Selection end ` &&
                   `(0-based) - change the two positions and press again to move the selection. The way back: ` &&
                   `click or select inside Field 1 or Field 2 and press Enter, and the backend shows the ` &&
                   `position it read from the request.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Focus & Cursor`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
            )->tag( `Title`
                )->a( n = `text` v = `Input`
            )->tag( `Label`
                )->a( n = `text` v = `Selection start`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( selstart )
            )->tag( `Label`
                )->a( n = `text` v = `Selection end`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( selend )
            )->tag( `Label`
                )->a( n = `text` v = `Field 1`
            )->tag( `Input`
                )->a( n = `id`     v = `BUTTON01`
                )->a( n = `value`  v = client->_bind( field_01 )
                )->a( n = `submit` v = client->_event( `ENTER` )
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `BUTTON01` )
                )->a( n = `text`  v = `focus here`
            )->tag( `Label`
                )->a( n = `text` v = `Field 2`
            )->tag( `Input`
                )->a( n = `id`     v = `BUTTON02`
                )->a( n = `value`  v = client->_bind( field_02 )
                )->a( n = `submit` v = client->_event( `ENTER` )
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `BUTTON02` )
                )->a( n = `text`  v = `focus here`
            )->tag( `Label`
                )->a( n = `text` v = `Cursor at the last Enter`
            )->tag( `Input`
                )->a( n = `enabled` b = abap_false
                )->a( n = `value`   v = client->_bind( reported ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.
ENDCLASS.
