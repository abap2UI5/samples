" @keywords polling interval auto refresh repeating tick timer_set timer_stop no_busy nav_app_call
" @summary The timer as a declaration: timer_set( ) names the event and the interval once, the framework keeps it ticking while the app has the screen, stops it while a called app is up and arms it again on the way back; timer_stop( ) ends it.
"! The imperative timer (cs_event-start_timer, Z2UI5_CL_SMP_APP_028) is armed
"! by the app and ends with every navigation - an app that wants its poll back
"! after a called app returned has to start it again. timer_set( ) DECLARES
"! the timer instead: the declaration is stored with the app, and the
"! framework arms it whenever this app gets the screen - the first display,
"! the return from a called app, a browser Back/Forward restore - and stops
"! it when the app is left. Calling it with other values replaces the timer,
"! timer_stop( ) ends it. One timer per app.
CLASS /z2ui5/cl_smp_app_549 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA ticks     TYPE i.
    DATA last_tick TYPE string.
    DATA interval  TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_549 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      " declared ONCE: from here on the framework raises TICK every two
      " seconds for as long as this app has the screen. no_busy keeps the
      " busy overlay down for the ticks - a poll must not flash the screen
      interval = `every 2 seconds`.
      client->timer_set( event = `TICK` delay_ms = 2000 no_busy = abap_true ).
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.

      " back from the called app: the view is displayed again and that is
      " all - the framework has already armed the declared timer again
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
            )->a( n = `title`          v = `abap2UI5 - Timer - Declared Timer (timer_set, timer_stop)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `The counter below is raised by a timer this app only DECLARED: one timer_set( ) call on the ` &&
                   `first start names the event and the interval, and the framework keeps it running. Change the ` &&
                   `interval or stop it with the buttons in the footer. Then call another app: the ticks stop ` &&
                   `while it has the screen and go on by themselves when you come back - this app re-arms nothing.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Ticks raised by the declared timer`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Declared interval` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( interval ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Ticks received` ).
    form->tag( `Text`
        )->a( n = `text` v = client->_bind( ticks ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Server time of the last tick` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( last_tick ) ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `Button`
                )->a( n = `text`  v = `Call another app`
                )->a( n = `icon`  v = `sap-icon://action`
                )->a( n = `press` v = client->_event( `CALL_APP` )
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = `Every second`
                )->a( n = `press` v = client->_event( `FAST` )
            )->tag( `Button`
                )->a( n = `text`  v = `Every 3 seconds`
                )->a( n = `press` v = client->_event( `SLOW` )
            )->tag( `Button`
                )->a( n = `text`  v = `Stop`
                )->a( n = `icon`  v = `sap-icon://stop`
                )->a( n = `type`  v = `Reject`
                )->a( n = `press` v = client->_event( `STOP` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.
        DATA temp1 TYPE REF TO /z2ui5/cl_smp_app_489.

    CASE client->get_event( ).

      WHEN `TICK`.

        " an ordinary backend event - the handler arms nothing
        ticks     = ticks + 1.
        last_tick = |{ sy-uzeit TIME = ISO }|.

      WHEN `FAST`.

        " other values replace the declared timer from this response on
        interval = `every second`.
        client->timer_set( event = `TICK` delay_ms = 1000 no_busy = abap_true ).

      WHEN `SLOW`.

        interval = `every 3 seconds`.
        client->timer_set( event = `TICK` delay_ms = 3000 no_busy = abap_true ).

      WHEN `STOP`.

        " ends the declared timer: it is not armed again when the app gets
        " the screen back, until the next timer_set( )
        interval = `stopped`.
        client->timer_stop( ).

      WHEN `CALL_APP`.

        " leaving stops the timer, coming back arms it - see main( )
        CREATE OBJECT temp1 TYPE /z2ui5/cl_smp_app_489.
        client->nav_app_call( temp1 ).

    ENDCASE.

  ENDMETHOD.

ENDCLASS.
