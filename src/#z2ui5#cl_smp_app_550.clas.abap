" @keywords stopwatch repeat interval poll cancel pause follow_up_action start_timer stop_timer
" @summary A timer armed once that repeats by itself - the fourth t_arg of start_timer - and the two ways stop_timer ends it: queued from a handler, and wired to a press, where it stops the timer in the browser without a round-trip.
"! cs_event-start_timer raises its backend event ONCE unless the fourth t_arg
"! asks for a repeat; then the browser arms the same tick again after every
"! applied response and the app does not re-arm it per tick (as
"! Z2UI5_CL_SMP_APP_028 does with its one-shot timer). cs_event-stop_timer is
"! the counterpart: no t_arg, the pending tick is cancelled and a repeating
"! timer is not armed again. A repeating timer also ends with every
"! navigation to another app - one that should come back by itself is
"! declared with timer_set( ) instead, see Z2UI5_CL_SMP_APP_549.
CLASS /z2ui5/cl_smp_app_550 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA ticks  TYPE i.
    DATA status TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_550 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE string_table.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      status = `not started`.
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( `START` ) IS NOT INITIAL.

      " armed ONCE. t_arg: the backend event, the delay in milliseconds, `X`
      " to keep the busy overlay down for the ticks, `X` to REPEAT
      ticks  = 0.
      status = `running - one tick a second, armed once`.
      CLEAR temp1.
      INSERT `TICK` INTO TABLE temp1.
      INSERT `1000` INTO TABLE temp1.
      INSERT `X` INTO TABLE temp1.
      INSERT `X` INTO TABLE temp1.
      client->follow_up_action(
          val   = /z2ui5/if_client=>cs_event-start_timer
          t_arg = temp1 ).

    ELSEIF client->check_on_event( `TICK` ) IS NOT INITIAL.

      " the tick is an ordinary event and arms nothing - the browser repeats
      " it. Ten ticks are enough: the handler ends the timer itself
      ticks = ticks + 1.

      IF ticks >= 10.

        status = `stopped by the backend after ten ticks`.
        client->follow_up_action( /z2ui5/if_client=>cs_event-stop_timer ).

      ENDIF.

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
            )->a( n = `title`          v = `abap2UI5 - Timer - Repeating Timer and stop_timer`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Start arms a REPEATING timer with one follow_up_action: the counter goes up every second ` &&
                   `and no handler re-arms anything. It ends in two ways. After ten ticks the backend queues ` &&
                   `stop_timer from its handler. Pause is stop_timer wired to the press: the browser stops the ` &&
                   `timer without a round-trip - the counter stands still and the status line, which only the ` &&
                   `backend writes, is not touched.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Repeating timer`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Ticks received` ).
    form->tag( `Text`
        )->a( n = `text` v = client->_bind( ticks ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Status written by the backend` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( status ) ).

    " Pause carries no backend event at all: the follow-up action itself is
    " the press handler, so the timer is stopped on the client
    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = `Start`
                )->a( n = `icon`  v = `sap-icon://media-play`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `START` )
            )->tag( `Button`
                )->a( n = `text`  v = `Pause (no round-trip)`
                )->a( n = `icon`  v = `sap-icon://media-pause`
                )->a( n = `press` v = client->follow_up_action( /z2ui5/if_client=>cs_event-stop_timer ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
