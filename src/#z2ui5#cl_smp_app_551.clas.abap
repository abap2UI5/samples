" @keywords tag purpose return result caller editor get_nav_tag check_on_nav_back check_nav_pending get_app_prev nav_app_call
" @summary One editor app called for two purposes: nav_app_call( tag = ... ) names why, and on the way back check_on_nav_back( ) and get_nav_tag( ) say which item the result belongs to. check_nav_pending( ) tells a round-trip that gives the screen away.
"! Calls the same editor (z2ui5_cl_smp_app_489) for two different items. The
"! tag of nav_app_call( ) is the caller's own note of WHY it calls; it travels
"! in the caller's draft, the called app never sees it, and get_nav_tag( )
"! answers it on the one round-trip the editor comes back on - so there is no
"! flag attribute per purpose. check_on_nav_back( ) is true on that round-trip
"! only, where check_on_navigated( ) is also true on the first start and on a
"! restore. check_nav_pending( ) answers, before a round-trip ends, whether
"! main( ) has already asked for a navigation.
CLASS /z2ui5/cl_smp_app_551 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA s_main      TYPE /z2ui5/cl_smp_app_489=>ty_s_result.
    DATA s_spare     TYPE /z2ui5/cl_smp_app_489=>ty_s_result.
    DATA last_return TYPE string.
    DATA last_event  TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_nav_back.
    METHODS editor_call
      IMPORTING
        s_item TYPE /z2ui5/cl_smp_app_489=>ty_s_result
        tag    TYPE string.
    METHODS model_init.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_551 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      model_init( ).
      view_display( ).

    ELSEIF client->check_on_nav_back( ) IS NOT INITIAL.

      " true only when an app this one called has just handed the screen
      " back - the moment to pick its result up. It implies
      " check_on_navigated( ), so it is asked first
      on_nav_back( ).
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.

      " every other arrival: a browser Back/Forward restore, an app state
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
            )->a( n = `title`          v = `abap2UI5 - Navigation - Tag a Call (get_nav_tag, check_on_nav_back)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Both Edit buttons call the same editor app, each with its own tag. Confirm or cancel there: ` &&
                   `on the way back get_nav_tag( ) answers the tag of the call that is returning, so the result ` &&
                   `lands on the right item without a flag attribute. Reset stays on this screen - compare the ` &&
                   `last line, which check_nav_pending( ) fills in after every handler.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Order items`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Main item` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_main-product ) ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_main-quantity ) ).
    form->tag( `Button`
        )->a( n = `text`  v = `Edit main item (tag MAIN)`
        )->a( n = `press` v = client->_event( `EDIT_MAIN` ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Spare item` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_spare-product ) ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( s_spare-quantity ) ).
    form->tag( `Button`
        )->a( n = `text`  v = `Edit spare item (tag SPARE)`
        )->a( n = `press` v = client->_event( `EDIT_SPARE` ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Last return (get_nav_tag)` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( last_return ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Last event (check_nav_pending)` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( last_event ) ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = `Reset`
                )->a( n = `press` v = client->_event( `RESET` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.

    DATA event TYPE string.
    event = client->get_event( ).

    CASE event.
      WHEN `EDIT_MAIN`.
        editor_call( s_item = s_main tag = `MAIN` ).
      WHEN `EDIT_SPARE`.
        editor_call( s_item = s_spare tag = `SPARE` ).
      WHEN `RESET`.
        model_init( ).
    ENDCASE.

    " what a base class or a helper does AFTER the app's own handlers: it
    " cannot know which of them navigated, and check_nav_pending( ) answers
    " exactly that - true from the moment main( ) has called nav_app_call( )
    " or nav_app_leave( ), so nothing is prepared for a screen that is
    " about to be given away
    IF client->check_nav_pending( ) IS NOT INITIAL.
      last_event = |{ event } - the screen goes to the editor|.
    ELSE.
      last_event = |{ event } - this app keeps the screen|.
    ENDIF.

  ENDMETHOD.


  METHOD on_nav_back.

    " the editor is the same class for both items - the tag this app gave
    " its nav_app_call( ) says which of the two calls is coming back
    DATA tag TYPE string.
    DATA event TYPE string.
    DATA temp1 TYPE REF TO /z2ui5/cl_smp_app_489.
    DATA editor LIKE temp1.
    tag = client->get_nav_tag( ).
    event = client->get_event( ).

    IF event IS INITIAL.
      last_return = |tag { tag }, left without an event|.
    ELSE.
      last_return = |tag { tag }, event { event }|.
    ENDIF.

    IF event <> `DATA_CONFIRMED`.
      RETURN.
    ENDIF.

    " on this round-trip get_app_prev( ) is the instance that just left
    temp1 ?= client->get_app_prev( ).
    editor = temp1.

    CASE tag.
      WHEN `MAIN`.
        s_main = editor->s_result.
      WHEN `SPARE`.
        s_spare = editor->s_result.
    ENDCASE.

  ENDMETHOD.


  METHOD editor_call.

    " the editor starts with the item it is called for ...
    DATA editor TYPE REF TO /z2ui5/cl_smp_app_489.
    CREATE OBJECT editor TYPE /z2ui5/cl_smp_app_489.
    editor->s_result = s_item.

    " ... and the tag comes back with the screen. It is stored in THIS
    " app's draft: the editor needs no change and never sees it
    client->nav_app_call( app = editor tag = tag ).

  ENDMETHOD.


  METHOD model_init.

    CLEAR s_main.
    s_main-product = `Notebook Basic 15`.
    s_main-quantity = `2`.
    CLEAR s_spare.
    s_spare-product = `Power Adapter`.
    s_spare-quantity = `1`.
    last_return = `nothing returned yet`.

  ENDMETHOD.

ENDCLASS.
