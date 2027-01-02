" @keywords toast message lost dropped survive saved confirmation keep_messages get_app_prev nav_app_call
" @summary A toast queued in the round-trip that navigates is dropped with the screen it belonged to. keep_messages = abap_true on nav_app_call( ) or nav_app_leave( ) carries it over, so "Note saved." survives the return to the list.
"! A message an app queues and the navigation it asks for in the same
"! round-trip do not go together by default: the view the message belonged to
"! is replaced, and the message is dropped with it. keep_messages = abap_true
"! hands the queued toasts and boxes to the next screen instead - on the way
"! there (nav_app_call, here) and on the way back (nav_app_leave, in the
"! editor z2ui5_cl_smp_app_553).
CLASS /z2ui5/cl_smp_app_552 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_note,
        text TYPE string,
      END OF ty_s_note.
    DATA t_note TYPE STANDARD TABLE OF ty_s_note WITH DEFAULT KEY.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_nav_back.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_552 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 LIKE t_note.
      DATA temp2 LIKE LINE OF temp1.
      DATA temp3 TYPE REF TO /z2ui5/cl_smp_app_553.
      DATA temp4 TYPE REF TO /z2ui5/cl_smp_app_553.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      CLEAR temp1.
      temp2-text = `Call the supplier`.
      INSERT temp2 INTO TABLE temp1.
      t_note = temp1.
      view_display( ).

    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.

      on_nav_back( ).
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( `NEW_KEEP` ) IS NOT INITIAL.

      " queued here, shown over the EDITOR: keep_messages carries what this
      " round-trip queued to the app that takes the screen
      client->message_toast_display( `New note - this toast was queued by the list` ).
      CREATE OBJECT temp3 TYPE /z2ui5/cl_smp_app_553.
      client->nav_app_call( app = temp3 keep_messages = abap_true ).

    ELSEIF client->check_on_event( `NEW_DROP` ) IS NOT INITIAL.

      " the default, shown for comparison: the toast belongs to the screen
      " this app gives away, and goes with it
      " abap2ui5lint-disable-next-line message-before-navigation -- the lost toast is what this button demonstrates
      client->message_toast_display( `New note - nobody will read this toast` ).
      CREATE OBJECT temp4 TYPE /z2ui5/cl_smp_app_553.
      client->nav_app_call( temp4 ).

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
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Navigation - Messages Across a Navigation (keep_messages)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Both New buttons queue a toast and call the editor in the same round-trip. With ` &&
                   `keep_messages the toast appears over the editor; without it the toast is dropped together ` &&
                   `with this screen. The editor offers the same choice on the way back: save a note there and ` &&
                   `watch whether "Note saved." reaches this list.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->ele( `List`
        )->a( n = `headerText` v = `Notes`
        )->a( n = `items`      v = client->_bind( t_note )
        )->tag( `StandardListItem`
            )->a( n = `title` v = `{TEXT}`
            )->a( n = `icon`  v = `sap-icon://notes` ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = `New note (keep_messages)`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `NEW_KEEP` )
            )->tag( `Button`
                )->a( n = `text`  v = `New note (toast dropped)`
                )->a( n = `press` v = client->_event( `NEW_DROP` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_nav_back.

    " the editor has left: it is the previous app on this round-trip, and
    " its public attributes are the result
    DATA temp5 TYPE REF TO /z2ui5/cl_smp_app_553.
    DATA editor LIKE temp5.
      DATA temp6 TYPE /z2ui5/cl_smp_app_552=>ty_s_note.
    temp5 ?= client->get_app_prev( ).
    editor = temp5.

    IF editor->saved = abap_true.
      CLEAR temp6.
      temp6-text = editor->text.
      INSERT temp6 INTO TABLE t_note.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
