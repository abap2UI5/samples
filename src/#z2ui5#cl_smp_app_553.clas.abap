"! The note editor called by z2ui5_cl_smp_app_552. Both Save buttons queue
"! the toast "Note saved." and leave in the same round-trip: with
"! nav_app_leave( keep_messages = abap_true ) the toast is shown after the
"! caller has rendered, without it the toast is dropped with this screen.
"! The caller reads text and saved from this instance through
"! get_app_prev( ). This app is a hidden helper (never listed on its own in
"! the overview).
CLASS /z2ui5/cl_smp_app_553 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA text  TYPE string.
    DATA saved TYPE abap_bool.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_553 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      text = `Order new labels`.
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( `SAVE_KEEP` ) IS NOT INITIAL.

      " the toast is queued by THIS app and shown over the caller: it waits
      " until the caller has rendered and comes ahead of the caller's own
      saved = abap_true.
      client->message_toast_display( `Note saved.` ).
      client->nav_app_leave( keep_messages = abap_true ).

    ELSEIF client->check_on_event( `SAVE_DROP` ) IS NOT INITIAL.

      " the default, shown for comparison: the note is saved all the same,
      " but nobody is told
      saved = abap_true.
      " abap2ui5lint-disable-next-line message-before-navigation -- the lost toast is what this button demonstrates
      client->message_toast_display( `Note saved.` ).
      client->nav_app_leave( ).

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
            )->a( n = `title`          v = `abap2UI5 - Navigation - Note Editor`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Both buttons save the note, queue the toast "Note saved." and return to the list in one ` &&
                   `round-trip. Only the first one passes keep_messages to nav_app_leave( ), and only then does ` &&
                   `the toast reach the list. The nav-back button leaves without saving.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `New note`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Text` ).
    form->tag( `Input`
        )->a( n = `value` v = client->_bind( text ) ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`  v = `Save (keep_messages)`
                )->a( n = `type`  v = `Emphasized`
                )->a( n = `press` v = client->_event( `SAVE_KEEP` )
            )->tag( `Button`
                )->a( n = `text`  v = `Save (toast dropped)`
                )->a( n = `press` v = client->_event( `SAVE_DROP` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
