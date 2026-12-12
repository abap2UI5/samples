" @keywords popup app dialog edit row factory nav_app_leave popup_destroy called app add delete
" @summary The app behind the dialog of Z2UI5_CL_SMP_APP_500 - it is a full app with its own state, shows a Dialog instead of a view, and leaves the edited table on itself for the caller.
CLASS /z2ui5/cl_smp_app_501 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " the whole table, edited in place: the caller reads it back off this
    " instance with get_app_prev( ), so it is PUBLIC and it is the contract
    " abap2ui5lint-disable-next-line unbound-public-attribute -- read by the caller, see above
    DATA t_table TYPE /z2ui5/cl_smp_app_500=>ty_t_row.
    DATA s_row   TYPE /z2ui5/cl_smp_app_500=>ty_s_row.

    CLASS-METHODS factory
      IMPORTING t_table       TYPE /z2ui5/cl_smp_app_500=>ty_t_row
                row_id        TYPE i
                edit          TYPE abap_bool
      RETURNING VALUE(result) TYPE REF TO /z2ui5/cl_smp_app_501.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA edit   TYPE abap_bool.
    DATA row_id TYPE i.

    METHODS on_init.
    METHODS on_event.
    METHODS popup_display.
    METHODS leave.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_501 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      on_init( ).
      popup_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      " this app owns a POPUP, not the main view slot, and calls no other app:
      " after the first call the branch is reached by a restored bookmark
      " only, where the dialog is gone and has to be shown again. The
      " framework pushes the model into a still-standing dialog by itself.
      popup_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD on_event.
        FIELD-SYMBOLS <row> TYPE /z2ui5/cl_smp_app_500=>ty_s_row.

    CASE client->get_event( ).

      WHEN `POPUP_EDIT`.
        READ TABLE t_table WITH KEY row_id = row_id ASSIGNING <row>.
        IF <row> IS ASSIGNED.
          <row> = s_row.
        ENDIF.
        leave( ).

      WHEN `POPUP_ADD`.
        INSERT s_row INTO TABLE t_table.
        leave( ).

      WHEN `POPUP_DELETE`.
        DELETE t_table WHERE row_id = row_id.
        leave( ).

      WHEN `POPUP_CLOSE`.
        leave( ).

    ENDCASE.

  ENDMETHOD.


  METHOD factory.

    CREATE OBJECT result.
    result->t_table = t_table.
    result->row_id  = row_id.
    result->edit    = edit.

  ENDMETHOD.


  METHOD on_init.

    " the one row the dialog edits; an add starts from an empty row that
    " already carries the id the caller handed over
    DATA temp1 TYPE /z2ui5/cl_smp_app_500=>ty_s_row.
    DATA temp2 TYPE /z2ui5/cl_smp_app_500=>ty_s_row.
    CLEAR temp1.
    READ TABLE t_table INTO temp2 WITH KEY row_id = row_id.
    IF sy-subrc = 0.
      temp1 = temp2.
    ELSE.
      CLEAR temp1.
      temp1-row_id = row_id.
    ENDIF.
    s_row = temp1.

  ENDMETHOD.


  METHOD leave.

    " no app passed: nav_app_leave( ) returns to the caller on the stack by
    " itself, and - unlike a get_app( ) on the stack id - survives a caller
    " whose draft has expired instead of failing the roundtrip
    client->popup_destroy( ).
    client->nav_app_leave( ).

  ENDMETHOD.


  METHOD popup_display.

    DATA popup TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp3 TYPE string.
    DATA dialog TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA buttons TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp4 TYPE string.
    popup = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core`
            )->a( n = `xmlns:form` v = `sap.ui.layout.form` ).

    IF edit = abap_true.
      temp3 = `Edit Row`.
    ELSE.
      temp3 = `Add Row`.
    ENDIF.
    dialog = popup->ele( `Dialog`
        )->a( n = `title`      t = temp3
        )->a( n = `afterClose` v = client->_event( `POPUP_CLOSE` ) ).

    " the key fields are locked once the row exists - an edit may not turn a
    " row into a different one
    temp1 = boolc( edit = abap_false ).
    temp2 = boolc( edit = abap_false ).
    dialog->ele( n = `SimpleForm` ns = `form`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form`
            )->tag( `Label`
                )->a( n = `text` v = `Carrier`
            )->tag( `Input`
                )->a( n = `value`   v = client->_bind( s_row-carrid )
                )->a( n = `enabled` b = temp1
            )->tag( `Label`
                )->a( n = `text` v = `Connection`
            )->tag( `Input`
                )->a( n = `value`   v = client->_bind( s_row-connid )
                )->a( n = `enabled` b = temp2
            )->tag( `Label`
                )->a( n = `text` v = `From`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( s_row-cityfrom )
            )->tag( `Label`
                )->a( n = `text` v = `To`
            )->tag( `Input`
                )->a( n = `value` v = client->_bind( s_row-cityto ) ).

    " the buttons are the Dialog's own aggregation, not the form's - held in
    " a variable and started as a new statement rather than climbed back to
    buttons = dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `Cancel`
            )->a( n = `press` v = client->_event( `POPUP_CLOSE` ) ).

    IF edit = abap_true.
      buttons->tag( `Button`
          )->a( n = `text`  v = `Delete`
          )->a( n = `type`  v = `Reject`
          )->a( n = `press` v = client->_event( `POPUP_DELETE` ) ).
    ENDIF.

    IF edit = abap_true.
      temp4 = `POPUP_EDIT`.
    ELSE.
      temp4 = `POPUP_ADD`.
    ENDIF.
    buttons->tag( `Button`
        )->a( n = `text`  v = `OK`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( temp4 ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
