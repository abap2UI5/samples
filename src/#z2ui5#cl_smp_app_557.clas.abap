" @keywords toast notification saved confirm duration milliseconds onclose closed event message_toast_display
" @summary The three parameters of message_toast_display( ): the text, how long the toast stays, and onclose - a backend event raised when the toast has gone, with or without the user.
"! message_toast_display( ) carries what an ABAP app decides about a toast:
"! the text, its duration in milliseconds (UI5's default is 3000) and the
"! name of a backend event its closing raises. Where the toast docks and how
"! it animates is the control's business and travels the other way - see
"! Z2UI5_CL_SMP_APP_381, which steers sap.m.MessageToast through the global
"! object.
CLASS /z2ui5/cl_smp_app_557 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA closed_count TYPE i.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_557 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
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
            )->a( n = `title`          v = `abap2UI5 - Message - MessageToast, Duration and Close Event`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `A toast is fire-and-forget by default. The first two buttons set how long it stays. The ` &&
                   `third names an onclose event: when the toast has gone the client raises it in the backend, ` &&
                   `and the counter below goes up - the hook for what should happen after the user has had ` &&
                   `time to read the message.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `message_toast_display( )`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `duration` ).
    form->tag( `Button`
        )->a( n = `text`  v = `One second`
        )->a( n = `press` v = client->_event( `SHORT` ) ).
    form->tag( `Button`
        )->a( n = `text`  v = `Six seconds`
        )->a( n = `press` v = client->_event( `LONG` ) ).

    form->tag( `Label`
        )->a( n = `text` v = `onclose` ).
    form->tag( `Button`
        )->a( n = `text`  v = `Toast with a close event`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( `WITH_EVENT` ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Close events received` ).
    form->tag( `Text`
        )->a( n = `text` v = client->_bind( closed_count ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.

    CASE client->get_event( ).

      WHEN `SHORT`.
        client->message_toast_display( text = `Gone after one second` duration = `1000` ).

      WHEN `LONG`.
        client->message_toast_display( text = `This one stays for six seconds` duration = `6000` ).

      WHEN `WITH_EVENT`.

        " onclose is the name of a BACKEND event, not a client callback
        client->message_toast_display( text = `The backend hears when this toast closes` onclose = `TOAST_CLOSED` ).

      WHEN `TOAST_CLOSED`.

        " raised by the client when the toast has gone - a plain backend
        " event like any button press
        closed_count = closed_count + 1.

    ENDCASE.

  ENDMETHOD.

ENDCLASS.
