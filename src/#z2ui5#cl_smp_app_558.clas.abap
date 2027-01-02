" @keywords literal text escape curly brace user input title mixed binding escape_literal
" @summary Text a user typed may contain a curly brace, which UI5 would read as a binding. a( t = ... ) renders a whole value literally; escape_literal( ) escapes just the text part where one attribute mixes it with a binding.
"! The page bootstraps with complex binding syntax, so a `{` in an attribute
"! value opens a binding. For a value that is text and nothing else the
"! builder has its own parameter: a( n = ... t = text ) escapes it. Where ONE
"! attribute holds text AND a binding, `t` would escape the binding as well -
"! there the text part alone goes through
"! z2ui5_cl_ui5_view_builder=>escape_literal( ) and the whole is passed as `v`.
CLASS /z2ui5/cl_smp_app_558 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA caption  TYPE string.
    DATA quantity TYPE i.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_558 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      caption  = `Stock {boxes}`.
      quantity = 12.
      view_display( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).

    ELSEIF client->check_on_event( `APPLY` ) IS NOT INITIAL.

      " the caption is written INTO the view, so a new one needs a new view
      view_display( ).

    ENDIF.

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:form`   v = `sap.ui.layout.form` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Binding - Literal Text Beside a Binding (escape_literal)`
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`     v = `The caption below is text a user may type - curly braces included - and it is written ` &&
                   `into the view twice. As a whole title it goes through a( t = ... ), which shows it literally. ` &&
                   `In the second line the same text stands beside a binding inside ONE attribute: there only ` &&
                   `the text part is escaped, with escape_literal( ), so the quantity next to it stays live. ` &&
                   `Change the caption, press Apply, and move the quantity.`
        )->a( n = `type`     v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class`    v = `sapUiSmallMargin` ).

    form = page->ele( n = `SimpleForm` ns = `form`
        )->a( n = `title`    v = `Input`
        )->a( n = `editable` b = abap_true
        )->ele( n = `content` ns = `form` ).

    form->tag( `Label`
        )->a( n = `text` v = `Caption (try a curly brace)` ).
    form->tag( `Input`
        )->a( n = `value` v = client->_bind( caption ) ).
    form->tag( `Button`
        )->a( n = `text`  v = `Apply`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( `APPLY` ) ).

    form->tag( `Label`
        )->a( n = `text` v = `Quantity` ).
    form->tag( `StepInput`
        )->a( n = `value` v = client->_bind( quantity )
        )->a( n = `min`   v = `0`
        )->a( n = `max`   v = `99` ).

    box = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    " the whole value is text: t escapes it, the braces are shown
    box->tag( `Title`
        )->a( n = `text`  t = caption
        )->a( n = `level` v = `H3` ).

    " text AND a binding in one attribute: escape the text part only and pass
    " the whole as v - with t the binding would be shown as text as well
    box->tag( `Text`
        )->a( n = `text` v = |{ /z2ui5/cl_ui5_view_builder=>escape_literal( caption ) }: { client->_bind( quantity ) } pieces| ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
