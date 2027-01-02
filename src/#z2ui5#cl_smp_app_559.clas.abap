" @keywords slot dialog control value getter id unbound textpath slotvalue slotbyid popup_display popup_close
" @summary A button in a dialog reads a control of the main view: an id is local to the view it was written in, so $controller.slotValue( ) names the view slot, the id and a getter, and the value travels as an event argument.
"! An event argument like `${$source>/...}` addresses DATA. Two helpers
"! address the live control tree of ANOTHER view slot instead, where the
"! wire's own view cannot reach by id:
"!   $controller.slotValue( 'MAIN', 'id', 'getValue' ) - what a control in
"!     that slot currently holds, through a getter without arguments. A miss
"!     (slot closed, id unknown, no such getter) is logged and arrives as an
"!     empty string, so the event is never lost.
"!   $controller.slotById( 'MAIN', 'id' ) - the control itself, for a reader
"!     that tolerates null such as $controller.textPath( ).
"! The slot keys are those of z2ui5_if_client=>cs_view. The Input here is
"! deliberately unbound: slotValue( ) is for what no binding carries. To CALL
"! a control, use cs_event-control_by_id.
CLASS /z2ui5/cl_smp_app_559 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA received_value TYPE string.
    DATA received_label TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS popup_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_559 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( `ASK` ) IS NOT INITIAL.
      popup_display( ).

    ELSEIF client->check_on_event( `SEND` ) IS NOT INITIAL.

      " both arguments were read on the client, from the MAIN view, at the
      " moment the dialog button was pressed
      received_value = client->get_event_arg( ).
      received_label = client->get_event_arg( 2 ).
      client->popup_destroy( ).

    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Event - Read a Control in Another View Slot (slotValue)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Type a note and press Send. The field is not bound, so opening the dialog tells the ` &&
                   `backend nothing about it. The Send button of the DIALOG then reads the field of the MAIN view ` &&
                   `with $controller.slotValue( ) and the text of its label with $controller.slotById( ), and ` &&
                   `hands both to the backend as event arguments.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Main view`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    " both controls carry an id - that is how the dialog finds them
    form->tag( `Label`
        )->a( n = `id`       v = `noteLabel`
        )->a( n = `text`     v = `Note for the driver`
        )->a( n = `labelFor` v = `noteInput` ).
    " abap2ui5lint-disable-next-line editable-control-without-binding -- the unbound field is what slotValue( ) reads
    form->tag( `Input`
        )->a( n = `id`          v = `noteInput`
        )->a( n = `placeholder` v = `Type a note ...` ).
    form->tag( `Button`
        )->a( n = `text`  v = `Send ...`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( `ASK` ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Value the backend received` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( received_value ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Label the backend received` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( received_label ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD popup_display.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp1 TYPE string_table.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title` v = `Send the note?`
        )->a( n = `type`  v = `Message` ).

    dialog->tag( `Text`
        )->a( n = `text` v = `The note is still only in the field of the main view.` ).

    " the dialog's own byId( ) ends at the dialog. The slot key names the
    " view to search - MAIN, NEST, NEST2, POPUP or POPOVER - and the getter
    " takes no arguments
    CLEAR temp1.
    INSERT `$controller.slotValue('MAIN','noteInput','getValue')` INTO TABLE temp1.
    INSERT `$controller.textPath($controller.slotById('MAIN','noteLabel'))` INTO TABLE temp1.
    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `Send`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event(
                val   = `SEND`
                t_arg = temp1 )
        )->tag( `Button`
            )->a( n = `text`  v = `Cancel`
            )->a( n = `press` v = client->follow_up_action( client->cs_event-popup_close ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
