CLASS /z2ui5/cl_smp_app_020 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " abap2ui5lint-disable-next-line unbound-public-attribute -- the result: the caller reads it back with get_app_prev( )
    DATA event TYPE string.

    CLASS-METHODS factory
      IMPORTING
        i_text          TYPE string
        i_cancel_text   TYPE string
        i_cancel_event  TYPE string
        i_confirm_text  TYPE string
        i_confirm_event TYPE string
      RETURNING
        VALUE(result)   TYPE REF TO /z2ui5/cl_smp_app_020.

  PROTECTED SECTION.
    DATA text          TYPE string.
    DATA cancel_text   TYPE string.
    DATA cancel_event  TYPE string.
    DATA confirm_text  TYPE string.
    DATA confirm_event TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_020 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
      DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.

    IF client->check_on_navigated( ) IS NOT INITIAL.

      " a popup sub-app: the dialog is shown on the first call and again
      " whenever the app regains the screen
      popup = /z2ui5/cl_ui5_view_builder=>factory(
          )->ele( n = `FragmentDefinition` ns = `core`
              )->a( n = `xmlns`      v = `sap.m`
              )->a( n = `xmlns:core` v = `sap.ui.core` ).

      " Escape closes a Dialog in the browser without asking the backend, and
      " this app would stay the running one with nothing on the screen - so
      " afterClose reports it as the cancel event, and the caller comes back
      dialog = popup->ele( `Dialog`
          )->a( n = `title`      v = `abap2UI5 - Popup to decide`
          )->a( n = `afterClose` v = client->_event( cancel_event ) ).

      dialog->tag( `MessageStrip`
          )->a( n = `text`     v = `A reusable decision popup opened as a sub-app: its text, button labels and events ` &&
                     `are passed in by the caller, and the pressed event is sent back.`
          )->a( n = `type`     v = `Information`
          )->a( n = `showIcon` b = abap_true
          )->a( n = `class`    v = `sapUiSmallMargin` ).

      dialog->ele( `VBox`
          )->tag( `Text`
              )->a( n = `text` t = text ).

      dialog->ele( `buttons`
          )->tag( `Button`
              )->a( n = `press` v = client->_event( cancel_event )
              )->a( n = `text`  t = cancel_text
          )->tag( `Button`
              )->a( n = `press` v = client->_event( confirm_event )
              )->a( n = `text`  t = confirm_text
              )->a( n = `type`  v = `Emphasized` ).

      client->popup_display( popup->stringify( ) ).

    ELSEIF client->check_on_event( cancel_event ) IS NOT INITIAL OR client->check_on_event( confirm_event ) IS NOT INITIAL.

      event = client->get_event( ).
      client->popup_destroy( ).
      client->nav_app_leave( ).
    ENDIF.

  ENDMETHOD.


  METHOD factory.

    CREATE OBJECT result.
    result->text          = i_text.
    result->cancel_text   = i_cancel_text.
    result->cancel_event  = i_cancel_event.
    result->confirm_text  = i_confirm_text.
    result->confirm_event = i_confirm_event.

  ENDMETHOD.

ENDCLASS.
