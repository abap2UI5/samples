" @keywords stack level draft id wizard jump several s_draft get_app get_app_prev nav_app_leave nav_app_call check_on_nav_back
" @summary Pages calling each other level by level, and one press that returns several levels at once: nav_app_leave( client->get_app( id ) ) loads the first page from the draft it was saved in - with the draft ids of client->get( )-s_draft on screen.
"! Every press on Deeper calls a new instance of this class. The bare
"! nav_app_leave( ) returns ONE level - to the caller. To go back further, an
"! app names the instance: get_app( id ) loads the app a draft id holds, and
"! nav_app_leave( app ) hands it the screen. The id used here is the one the
"! second level finds in get( )-s_draft-id_prev_app_stack on its first
"! round-trip - the draft the first level was saved in when it called - and
"! passes on to every level below it. The loaded instance comes back with
"! its own position in the stack, and check_on_nav_back( ) is true for it.
"!
"! To the direct caller it is always the bare nav_app_leave( ): it goes there
"! by itself and survives a caller whose draft has expired.
CLASS /z2ui5/cl_smp_app_554 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_draft,
        id                TYPE string,
        id_prev           TYPE string,
        id_prev_app       TYPE string,
        id_prev_app_stack TYPE string,
      END OF ty_s_draft.
    DATA s_draft    TYPE ty_s_draft.
    DATA note       TYPE string.
    DATA arrival    TYPE string.
    DATA first_note TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    DATA level    TYPE i.
    DATA id_first TYPE string.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_554 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE REF TO /z2ui5/cl_smp_app_554.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      CASE level.

        WHEN 0.

          " started from outside: this instance is the first level
          level   = 1.
          arrival = `started`.

        WHEN 2.

          " called by the first level: its draft id is on the stack, and only
          " here - the levels below get it handed down
          id_first = client->get( )-s_draft-id_prev_app_stack.

      ENDCASE.

      note = |note of level { level }|.
      view_display( ).

    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.

      " true for the direct return and for the jump over several levels
      " alike; get_app_prev( ) is the instance that just left
      temp1 ?= client->get_app_prev( ).
      arrival = |back from level { temp1->level }|.
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.
      DATA temp2 TYPE REF TO /z2ui5/cl_smp_app_554.
    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.

    " the four draft ids of THIS round-trip, copied for the display
    MOVE-CORRESPONDING client->get( )-s_draft TO s_draft.

    IF id_first IS NOT INITIAL.

      " get_app( id ) is a read as well: the first level's instance as its
      " draft holds it, without navigating anywhere
      temp2 ?= client->get_app( id_first ).
      first_note = temp2->note.

    ENDIF.

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Navigation - Return Several Levels Up (get_app)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Change the note, then go Deeper a few times: every level is a new instance of this app. ` &&
                   `The nav-back button returns one level. Back to the first level returns all of them at once - ` &&
                   `the first page is loaded from its draft with get_app( id ) and handed the screen, and it ` &&
                   `shows the note it held when it called on.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    t = |Level { level }|
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Note of this level` ).
    form->tag( `Input`
        )->a( n = `value` v = client->_bind( note ) ).

    form->tag( `Label`
        )->a( n = `text` v = `How this level got the screen` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( arrival ) ).

    IF id_first IS NOT INITIAL.

      form->tag( `Label`
          )->a( n = `text` v = `Note of the first level, read with get_app( id )` ).
      form->tag( `Input`
          )->a( n = `enabled` b = abap_false
          )->a( n = `value`   v = client->_bind( first_note ) ).

    ENDIF.

    form->tag( `Label`
        )->a( n = `text` v = `s_draft-id (this round-trip)` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_draft-id ) ).

    form->tag( `Label`
        )->a( n = `text` v = `s_draft-id_prev (the round-trip before)` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_draft-id_prev ) ).

    form->tag( `Label`
        )->a( n = `text` v = `s_draft-id_prev_app (the previous app)` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_draft-id_prev_app ) ).

    form->tag( `Label`
        )->a( n = `text` v = `s_draft-id_prev_app_stack (the caller)` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_draft-id_prev_app_stack ) ).

    bar = page->ele( `footer`
        )->ele( `OverflowToolbar` ).

    bar->tag( `ToolbarSpacer` ).

    IF id_first IS NOT INITIAL.

      bar->tag( `Button`
          )->a( n = `text`  v = `Back to the first level`
          )->a( n = `icon`  v = `sap-icon://home`
          )->a( n = `press` v = client->_event( `FIRST` ) ).

    ENDIF.

    bar->tag( `Button`
        )->a( n = `text`  v = `Deeper`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( `DEEPER` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.
        DATA next TYPE REF TO /z2ui5/cl_smp_app_554.

    CASE client->get_event( ).

      WHEN `DEEPER`.

        CREATE OBJECT next TYPE /z2ui5/cl_smp_app_554.
        next->level    = level + 1.
        next->id_first = id_first.
        next->arrival  = |called by level { level }|.
        client->nav_app_call( next ).

      WHEN `FIRST`.

        " several levels in one step: the instance the draft holds takes
        " the screen, and the levels in between are left behind
        client->nav_app_leave( client->get_app( id_first ) ).

    ENDCASE.

  ENDMETHOD.

ENDCLASS.
