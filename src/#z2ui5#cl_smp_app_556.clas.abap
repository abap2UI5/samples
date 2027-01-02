" @keywords html iframe document report page sapevent link form post cl_gui_html_viewer htmlframe custom control
" @summary A complete HTML page the app writes itself, shown in a frame beside the UI5 controls - and its sapevent: links and form talking back to the app as ordinary backend events, the way cl_gui_html_viewer does in the SAP GUI.
"! z2ui5.cc.HTMLFrame shows a document of its own: HTML with its own styles,
"! written by the app and bound as `content`. A click on a link
"! &lt;a href="sapevent:ACTION?query"&gt; and the submit of a
"! &lt;form action="sapevent:ACTION"&gt; do not navigate anywhere - the control
"! fires its `sapevent` event with three parameters: `action`, `getdata` (the
"! query of a link, or the fields of a form sent with method get) and
"! `postdata` (the fields of a form sent with method post, urlencoded). The
"! app answers by writing a new document into the bound attribute.
"!
"! Script inside the document does not run: the frame inherits the page's
"! content security policy. The document here is built from the app's own
"! constants; text that comes from a user or a database is escaped for HTML
"! before it is written into such a page.
CLASS /z2ui5/cl_smp_app_556 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA html     TYPE string.
    DATA action   TYPE string.
    DATA getdata  TYPE string.
    DATA postdata TYPE string.

  PROTECTED SECTION.
    TYPES:
      BEGIN OF ty_s_order,
        id       TYPE string,
        customer TYPE string,
        status   TYPE string,
      END OF ty_s_order.
    DATA t_order  TYPE STANDARD TABLE OF ty_s_order WITH EMPTY KEY.
    DATA selected TYPE string.
    DATA filter   TYPE string.
    DATA client   TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS html_build.
    METHODS model_init.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_556 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ).

      model_init( ).
      view_display( ).

    ELSEIF client->check_on_navigated( ).
      view_display( ).

    ELSEIF client->check_on_event( `SAPEVENT` ).
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form`
            )->a( n = `xmlns:z2ui5`  v = `z2ui5.cc` ).

    DATA(page) = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Control Behaviour - HTML Page with sapevent Links`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `The bordered area is a frame holding an HTML page this app wrote in ABAP, styles included. ` &&
                   `Click an order number or send the filter form: neither navigates, each arrives in the ` &&
                   `backend as the event of the HTMLFrame control, and the app answers with a new document. ` &&
                   `The fields below show the three parameters of the last event as they arrived.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    " the document is BOUND, never written into the view as a literal: the
    " braces of its CSS would be read as binding syntax there. Changing the
    " bound attribute renders the frame anew
    page->tag( n = `HTMLFrame` ns = `z2ui5`
        )->a( n = `content`  v = client->_bind( html )
        )->a( n = `height`   v = `18rem`
        )->a( n = `title`    v = `Orders report`
        )->a( n = `sapevent` v = client->_event(
            val   = `SAPEVENT`
            t_arg = VALUE #( ( `${$parameters>/action}` )
                             ( `${$parameters>/getdata}` )
                             ( `${$parameters>/postdata}` ) ) ) ).

    DATA(form) = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Last sapevent`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `action` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( action ) ).

    form->tag( `Label`
        )->a( n = `text` v = `getdata` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( getdata ) ).

    form->tag( `Label`
        )->a( n = `text` v = `postdata` ).
    form->tag( `Input`
        )->a( n = `enabled` b = abap_false
        )->a( n = `value`   v = client->_bind( postdata ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD on_event.

    action   = client->get_event_arg( ).
    getdata  = client->get_event_arg( 2 ).
    postdata = client->get_event_arg( 3 ).

    CASE action.

      WHEN `SELECT`.

        " a link: sapevent:SELECT?id=1002 - the query arrives as getdata
        selected = substring_after( val = getdata sub = `id=` ).

      WHEN `FILTER`.

        " a form sent with method post: its fields arrive urlencoded as
        " postdata, here status=open
        filter = substring_after( val = postdata sub = `status=` ).

    ENDCASE.

    html_build( ).

  ENDMETHOD.


  METHOD html_build.

    DATA(options) = ``.
    DATA(rows) = ``.

    LOOP AT VALUE string_table( ( `all` ) ( `open` ) ( `shipped` ) ) REFERENCE INTO DATA(status).

      DATA(chosen) = COND string( WHEN status->* = filter THEN ` selected` ).
      options = |{ options }<option value="{ status->* }"{ chosen }>{ status->* }</option>|.

    ENDLOOP.

    LOOP AT t_order REFERENCE INTO DATA(order).

      IF filter <> `all` AND order->status <> filter.
        CONTINUE.
      ENDIF.

      DATA(marked) = COND string( WHEN order->id = selected THEN ` class="selected"` ).
      rows = |{ rows }<tr{ marked }><td><a href="sapevent:SELECT?id={ order->id }">{ order->id }</a></td>| &&
             |<td>{ order->customer }</td><td>{ order->status }</td></tr>|.

    ENDLOOP.

    " a whole page: head, styles and body. The CSS is the document's own and
    " does not reach the UI5 controls around the frame. Its braces stay as
    " they are: this string is bound DATA and never part of the view XML, so
    " no XMLView parser reads it
    " abap2ui5lint-disable unescaped-brace-in-style
    html = `<html><head><style>` &&
           `body { font-family: Arial, sans-serif; margin: 1rem; }` &&
           `table { border-collapse: collapse; margin-top: 1rem; }` &&
           `td, th { border: 1px solid #cccccc; padding: 0.4rem 0.8rem; text-align: left; }` &&
           `tr.selected { background: #e5f0fa; font-weight: bold; }` &&
           `</style></head><body>` &&
           `<form action="sapevent:FILTER" method="post">Status ` &&
           |<select name="status">{ options }</select> | &&
           `<button type="submit">Filter</button></form>` &&
           `<table><tr><th>Order</th><th>Customer</th><th>Status</th></tr>` &&
           |{ rows }</table></body></html>|.
    " abap2ui5lint-enable unescaped-brace-in-style

  ENDMETHOD.


  METHOD model_init.

    t_order = VALUE #(
        ( id = `1001` customer = `Very Best Screens`  status = `open` )
        ( id = `1002` customer = `Titanium`           status = `shipped` )
        ( id = `1003` customer = `Technocom`          status = `open` )
        ( id = `1004` customer = `Red Point Stores`   status = `shipped` ) ).
    filter = `all`.

    html_build( ).

  ENDMETHOD.

ENDCLASS.
