" @keywords livechange keystroke typing delay pause throttle search roundtrip debounce_ms check_queue_last s_ctrl
" @summary Two liveChange wires side by side: the one with check_queue_last alone sends a round-trip for almost every keystroke, the one with debounce_ms waits until the typing has paused and sends one - the backend ends on the same value either way.
"! A per-keystroke wire (liveChange, liveSearch) that round-trips at once
"! costs the backend one call per keystroke it can keep up with.
"! s_ctrl-debounce_ms holds the event back instead: every further firing on
"! the wire restarts the delay, and only when the wire has been quiet for
"! that many milliseconds is the LAST firing sent - with the event
"! parameters it carried. A debounced wire keeps its last event like a
"! check_queue_last one, so nothing typed is lost. Zero is immediate.
"!
"! Needs abap2UI5 newer than 1.153.0 - debounce_ms is appended to
"! ty_s_event_control after that release; on an older framework the class
"! does not activate (unknown component of s_ctrl).
CLASS /z2ui5/cl_smp_app_555 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA queued_backend    TYPE string.
    DATA queued_count      TYPE i.
    DATA debounced_backend TYPE string.
    DATA debounced_count   TYPE i.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_555 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( `QUEUED` ) IS NOT INITIAL.

      queued_backend = client->get_event_arg( ).
      queued_count   = queued_count + 1.

    ELSEIF client->check_on_event( `DEBOUNCED` ) IS NOT INITIAL.

      debounced_backend = client->get_event_arg( ).
      debounced_count   = debounced_count + 1.

    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    " Both Inputs below round-trip while the user types, on purpose: this
    " sample EXISTS to count those round-trips, with and without a debounce.
    " abap2ui5lint-disable live-event-roundtrip

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA grid TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp1 TYPE /z2ui5/if_client=>ty_s_event_control.
    DATA temp2 TYPE /z2ui5/if_client=>ty_s_event_control.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock`  v = `true`
            )->a( n = `height`        v = `100%`
            )->a( n = `xmlns`         v = `sap.m`
            )->a( n = `xmlns:mvc`     v = `sap.ui.core.mvc`
            )->a( n = `xmlns:layout`  v = `sap.ui.layout` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Event - Debounce a Per-Keystroke Wire (debounce_ms)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Type the same word into both fields and compare the round-trip counters. The left wire ` &&
                   `sends as fast as the backend answers, so a word costs several round-trips. The right wire ` &&
                   `carries s_ctrl-debounce_ms = 500: it waits until you have stopped typing for half a second ` &&
                   `and then sends the last keystroke once. Use it where every round-trip is real work - a ` &&
                   `search that reads the database, a validation against another system.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    " The Inputs are deliberately NOT bound: the keystroke travels as the
    " event argument ${$parameters>/value} and nowhere else, so what the
    " backend Text shows is exactly what the wire delivered.
    grid = page->ele( n = `Grid` ns = `layout`
        )->a( n = `defaultSpan` v = `XL6 L6 M6 S12`
        )->ele( n = `content` ns = `layout` ).

    " left: no debounce - check_queue_last keeps the last keystroke of a
    " round-trip in flight, and every pause-free keystroke still costs one
    CLEAR temp1.
    temp1-check_queue_last = abap_true.
    temp1-check_no_busy = abap_true.
    grid->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Title`
            )->a( n = `text`  v = `No debounce - a round-trip per keystroke`
            )->a( n = `level` v = `H4`
        )->tag( `Input`
            )->a( n = `placeholder` v = `Type a word ...`
            )->a( n = `liveChange`  v = client->_event(
                val    = `QUEUED`
                arg    = `${$parameters>/value}`
                s_ctrl = temp1 )
        )->tag( `Label`
            )->a( n = `text` v = `Value in the backend`
        )->tag( `Text`
            )->a( n = `text` v = client->_bind( queued_backend )
        )->tag( `Label`
            )->a( n = `text` v = `Round-trips`
        )->tag( `Text`
            )->a( n = `text` v = client->_bind( queued_count ) ).

    " right: the same wire with debounce_ms - the event waits until the
    " wire has been quiet for 500 ms, then the last firing is sent once
    CLEAR temp2.
    temp2-debounce_ms = 500.
    temp2-check_no_busy = abap_true.
    grid->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Title`
            )->a( n = `text`  v = `debounce_ms = 500 - one round-trip per pause`
            )->a( n = `level` v = `H4`
        )->tag( `Input`
            )->a( n = `placeholder` v = `Type a word ...`
            )->a( n = `liveChange`  v = client->_event(
                val    = `DEBOUNCED`
                arg    = `${$parameters>/value}`
                s_ctrl = temp2 )
        )->tag( `Label`
            )->a( n = `text` v = `Value in the backend`
        )->tag( `Text`
            )->a( n = `text` v = client->_bind( debounced_backend )
        )->tag( `Label`
            )->a( n = `text` v = `Round-trips`
        )->tag( `Text`
            )->a( n = `text` v = client->_bind( debounced_count ) ).

    client->view_display( view->stringify( ) ).

    " abap2ui5lint-enable live-event-roundtrip

  ENDMETHOD.

ENDCLASS.
