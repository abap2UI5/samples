" @keywords confirm warning error success information dialog action icon onclose message_box_display
" @summary Every MessageBox type - confirm, warning, error, success, information - and what a custom action button changes about the answer, with an icon of its own.
" @docs https://abap2ui5.github.io/docs/cookbook/translation_messages/message
CLASS /z2ui5/cl_smp_app_382 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA title TYPE string.
    DATA message TYPE string.
    DATA details TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS on_init.
    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_382 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    page = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form`
            )->ele( `Shell`
                )->ele( `Page`
                    )->a( n = `title`          v = `abap2UI5 - Message - MessageBox, Types and Custom Actions`
                    )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
                    )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `Open a MessageBox of each type, or a custom one with your own actions, and close it: ` &&
                   `onclose raises a backend event that carries the pressed button, and the toast shows it - ` &&
                   `OK or CANCEL for confirm, CLOSE for error, Approve or Reject for the custom box, which also ` &&
                   `replaces the icon of its type with a question mark.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    page->ele( `headerContent`
        )->tag( `Link`
            )->a( n = `text`   v = `UI5 Demo Kit`
            )->a( n = `target` v = `_blank`
            )->a( n = `href`   v = `https://sdk.openui5.org/entity/sap.m.MessageBox/sample/sap.m.sample.MessageBox` ).

    page->ele( `Panel`
        )->a( n = `headerText` v = `Message Box Configuration`
        )->ele( n = `SimpleForm` ns = `form`
            )->a( n = `title`    v = `Settings`
            )->a( n = `editable` b = abap_true
            )->ele( n = `content` ns = `form`
                )->tag( `Label`
                    )->a( n = `text` v = `Title`
                )->tag( `Input`
                    )->a( n = `value` v = client->_bind( title )
                )->tag( `Label`
                    )->a( n = `text` v = `Message`
                )->tag( `Input`
                    )->a( n = `value` v = client->_bind( message )
                )->tag( `Label`
                    )->a( n = `text` v = `Details`
                )->tag( `TextArea`
                    )->a( n = `value` v = client->_bind( details )
                    )->a( n = `rows`  v = `3` ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `Text`
                )->a( n = `text` v = `Open Message Box:`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `confirm` )
                )->a( n = `text`  v = `Confirm`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `information` )
                )->a( n = `text`  v = `Information`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `success` )
                )->a( n = `text`  v = `Success`
                )->a( n = `type`  v = `Accept`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `warning` )
                )->a( n = `text`  v = `Warning`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `error` )
                )->a( n = `text`  v = `Error`
                )->a( n = `type`  v = `Reject`
            )->tag( `Button`
                )->a( n = `press` v = client->_event( `CUSTOM` )
                )->a( n = `text`  v = `Custom`
                )->a( n = `type`  v = `Emphasized` ).

    client->view_display( page->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.
        DATA temp1 TYPE string_table.

    " every box names BOX_CLOSED as its onclose event: the button the user
    " pressed comes back as the first event argument - the type's default
    " (OK, CANCEL, CLOSE) or one of the custom actions
    CASE client->get_event( ).
      WHEN `BOX_CLOSED`.
        client->message_toast_display( |Answer: { client->get_event_arg( ) }| ).
      WHEN `CUSTOM`.
        " the type decides the icon; icon overrides it - a
        " sap.m.MessageBox.Icon name as here, or a sap-icon:// URI
        " abap2ui5lint-disable message-box-removed-parameter -- icon is a parameter of message_box_display( ) in abap2UI5 1.153.0
        CLEAR temp1.
        INSERT `Approve` INTO TABLE temp1.
        INSERT `Reject` INTO TABLE temp1.
        client->message_box_display(
            text             = message
            title            = title
            type             = `information`
            icon             = `QUESTION`
            details          = details
            actions          = temp1
            emphasizedaction = `Approve`
            onclose          = `BOX_CLOSED` ).
        " abap2ui5lint-enable message-box-removed-parameter
      WHEN OTHERS.
        client->message_box_display(
            text    = message
            title   = title
            type    = client->get_event( )
            details = details
            onclose = `BOX_CLOSED` ).
    ENDCASE.

  ENDMETHOD.


  METHOD on_init.

    title   = `abap2UI5`.
    message = `This is a message box.`.
    details = `These are additional details about the message.`.

  ENDMETHOD.

ENDCLASS.
