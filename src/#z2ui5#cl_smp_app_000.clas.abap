" @keywords overview launchpad catalogue index all samples search start tiles
" @summary Every sample in this repository as a searchable list, grouped along the learning path - the app the other 145 are reached from.
CLASS /z2ui5/cl_smp_app_000 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    DATA search TYPE string.

    TYPES:
      BEGIN OF ty_s_tile,
        group    TYPE string,
        header   TYPE string,
        sub      TYPE string,
        " never rendered - only fed into the search, so a sample is found by
        " words that do not fit into the 60 characters of its DESCRIPT
        " (synonyms, control names, the abap2UI5 API it uses)
        keywords TYPE string,
        " the blurb of the learning-path stage the tile opens, on the FIRST
        " tile of its group only - rendered once under the group title, so
        " the app can say what a stage is for the way the catalogue page does
        intro    TYPE string,
        " the class's folder relative to the repository root - the class name
        " does not encode it (FOLDER_LOGIC=PREFIX), so the generator supplies
        " it and source_url( ) builds the GitHub link from it
        path     TYPE string,
        app      TYPE string,
      END OF ty_s_tile.
    TYPES ty_t_tile TYPE STANDARD TABLE OF ty_s_tile WITH DEFAULT KEY.

  PROTECTED SECTION.
    TYPES:
      BEGIN OF ty_s_block,
        group TYPE string,
        base  TYPE string,
        width TYPE i,
      END OF ty_s_block.
    TYPES ty_t_block TYPE STANDARD TABLE OF ty_s_block WITH DEFAULT KEY.

    " sap.ui.core.IconColor knows no blue - Positive, Critical, Negative and
    " Neutral are the semantic four - so the interactive icons of the header
    " carry the accent of the sap_horizon theme as a plain CSS colour, and the
    " one that leads nowhere keeps the semantic grey
    CONSTANTS:
      BEGIN OF cs_color,
        active   TYPE string VALUE `#0064D9`,
        inactive TYPE string VALUE `Neutral`,
      END OF cs_color.

    " what a marker at the end of a title means - (A), (C), (A,C). Written by
    " the generator from scripts/lib/markers.mjs, the one legend SAMPLES.md
    " and catalogue.json render too, so the three cannot drift
    CONSTANTS c_legend TYPE string VALUE `Markers on a title: (A) performs a frontend action (client->follow_up_action( ), or drag and drop); (C) uses an abap2UI5 custom control (the z2ui5.cc namespace); (A,C) both`.

    CONSTANTS:
      BEGIN OF cs_event,
        search  TYPE string VALUE `SEARCH`,
        nav     TYPE string VALUE `NAV_APP`,
        install TYPE string VALUE `INSTALL`,
      END OF cs_event.

    " the three sample repositories, in the order the header renders them -
    " each one is installed on its own, so the header asks per entry whether
    " its overview app is on THIS system. Like every class name of this app
    " without the z2ui5_ prefix - own_prefix( ) puts the installation's in
    " front, see there
    CONSTANTS:
      BEGIN OF cs_class,
        samples      TYPE string VALUE `cl_smp_app_000`,
        controls     TYPE string VALUE `cl_smpc_app_000`,
        " the overview app of samples-controls before its 2026-08 rename to
        " the three-digit number scheme - an installation that predates it
        " still answers to this name (the dmo-era name is older still and no
        " longer tried)
        controls_old TYPE string VALUE `cl_smpc_app_overview`,
        stack        TYPE string VALUE `cl_smps_app_000`,
        " the overview app of samples-stack before its 2026-08 rename to
        " three-digit app numbers - an installation that predates it still
        " answers to this name
        stack_old    TYPE string VALUE `cl_smps_app_00`,
      END OF cs_class.

    CONSTANTS:
      BEGIN OF cs_url,
        docs      TYPE string VALUE `https://abap2UI5.org`,
        samples   TYPE string VALUE `https://github.com/abap2UI5/samples`,
        controls  TYPE string VALUE `https://github.com/abap2UI5/samples-controls`,
        stack     TYPE string VALUE `https://github.com/abap2UI5/samples-stack`,
      END OF cs_url.

    DATA client TYPE REF TO /z2ui5/if_client.
    DATA:
      BEGIN OF s_scroll,
        id TYPE string,
        x  TYPE i,
        y  TYPE i,
      END OF s_scroll.

    METHODS on_event.
    METHODS app_call
      IMPORTING
        classname TYPE string.
    METHODS scroll_restore.
    "! The page opens with the cursor in the filter, so the first key you press
    "! searches - and it is replayed after every filter roundtrip, with the
    "! cursor at the end of what is already typed, so typing can continue.
    METHODS focus_search.
    METHODS view_display.
    "! The first header row, a Bar in the page's CUSTOM HEADER. Left the app
    "! title and, inside a call stack, the back button the stock page header
    "! would render on its own. Right one icon per sample
    "! repository of the abap2UI5 family - it jumps into that repository's
    "! overview app when the app is on this system and says how to install it
    "! when it is not - then a wider gap and what leaves the system: the
    "! documentation and GitHub. Exactly one entry of the row is inactive: the
    "! repository you are looking at, there is nowhere to go from it.
    METHODS render_header
      IMPORTING
        page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    "! The second header row: the filter over the tile list.
    METHODS render_sub_header
      IMPORTING
        page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    "! A repository that is not on this system stays clickable and says what is
    "! missing - a popover on the icon that was pressed, with the GitHub link
    "! to install it from.
    METHODS install_display
      IMPORTING
        anchor TYPE string
        href   TYPE string
        name   TYPE string.
    "! @parameter name      | the entry's name - the tooltip opens with it and the
    "!                        popover of an uninstalled repository is titled after it
    "! @parameter class_old | the overview app's PREVIOUS name, tried when CLASS is
    "!                        not on the system: a repository that renamed its
    "!                        overview app is installed under both names in the wild
    "!                        for a while
    "! @parameter group_start | this entry opens the second group of the header
    "!                          row, so it carries the wider margin that sets the
    "!                          two groups apart - see render_header( )
    METHODS header_button
      IMPORTING
        toolbar     TYPE REF TO /z2ui5/cl_ui5_view_builder
        icon        TYPE string
        name        TYPE string
        descr       TYPE string
        href        TYPE string
        class       TYPE string OPTIONAL
        class_old   TYPE string OPTIONAL
        here        TYPE abap_bool DEFAULT abap_false
        group_start TYPE abap_bool DEFAULT abap_false.
    "! the press wire of a button whose target is EXTERNAL: a Button carries no
    "! href, and cs_event-open_new_tab is same-origin only, so the new tab is
    "! opened by the URLHELPER frontend action - client-side, inside the click
    "! handler, which is what keeps the popup blocker quiet
    METHODS open_url
      IMPORTING
        href          TYPE string
      RETURNING
        VALUE(result) TYPE string.
    "! the sample's ABAP source on GitHub - the file is named after the class,
    "! the folder comes from the tile because the class name does not encode it
    METHODS source_url
      IMPORTING
        tile          TYPE ty_s_tile
      RETURNING
        VALUE(result) TYPE string.
    METHODS class_installed
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.
    " the prefix this installation's classes carry - see the method
    METHODS own_prefix
      RETURNING
        VALUE(result) TYPE string.
    METHODS get_catalog
      RETURNING
        VALUE(result) TYPE ty_t_tile.
    METHODS catalog_filter
      IMPORTING
        t_catalog     TYPE ty_t_tile
      RETURNING
        VALUE(result) TYPE ty_t_tile.
    METHODS block_widths
      IMPORTING
        t_catalog     TYPE ty_t_tile
      RETURNING
        VALUE(result) TYPE ty_t_block.
    METHODS header_width
      IMPORTING
        header        TYPE string
      RETURNING
        VALUE(result) TYPE i.
    METHODS header_base
      IMPORTING
        header        TYPE string
      RETURNING
        VALUE(result) TYPE string.
    METHODS group_titles_needed
      IMPORTING
        t_catalog     TYPE ty_t_tile
      RETURNING
        VALUE(result) TYPE abap_bool.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_smp_app_000 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.

      view_display( ).
      focus_search( ).

    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.

      " focus first, scroll second: focusing a control can scroll it into view,
      " and the restored scroll position is the one that must survive
      focus_search( ).
      scroll_restore( ).
      view_display( ).

    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.


  METHOD on_event.

    CASE client->get_event( ).
      WHEN cs_event-search.

        view_display( ).
        focus_search( ).

      WHEN cs_event-nav.

        " a header button - the app to jump to travels as the event argument
        app_call( client->get_event_arg( ) ).

      WHEN cs_event-install.

        " a header icon whose repository is not on this system - anchor class,
        " GitHub URL and repository name travel as the event arguments
        install_display( anchor = client->get_event_arg( )
                         href   = client->get_event_arg( 2 )
                         name   = client->get_event_arg( 3 ) ).

      WHEN OTHERS.

        " a tile - the event IS the class name of the sample
        app_call( client->get_event( ) ).

    ENDCASE.

  ENDMETHOD.


  METHOD app_call.

    DATA li_app TYPE REF TO /z2ui5/if_app.

    " a tile and a header button name the class without the prefix
    DATA name TYPE string.
        DATA error TYPE REF TO cx_root.
    name = to_upper( |{ own_prefix( ) }{ classname }| ).

    TRY.
        CREATE OBJECT li_app TYPE (name).
        MOVE-CORRESPONDING client->get( )-s_scroll-main TO s_scroll.
        client->nav_app_call( li_app ).

      CATCH cx_root INTO error.
        " a press that does nothing at all is the worst answer this page can
        " give, and it is what the silent catch here used to produce. The class
        " name is dynamic, so only the running system knows why it did not
        " start - the class was not installed with the rest, the release cannot
        " activate it, one of the classes it references is missing - and none
        " of that is guessable from the outside. Say it instead of swallowing it.
        client->message_box_display( text = |{ name }: { error->get_text( ) }|
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.


  METHOD focus_search.

    DATA temp1 TYPE string_table.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    CLEAR temp1.
    INSERT `search` INTO TABLE temp1.
    temp2 = |{ strlen( search ) }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |{ strlen( search ) }|.
    INSERT temp3 INTO TABLE temp1.
    client->follow_up_action(
        val   = /z2ui5/if_client=>cs_event-set_focus
        t_arg = temp1 ).

  ENDMETHOD.


  METHOD scroll_restore.
    DATA temp3 TYPE string_table.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 LIKE LINE OF temp3.

    IF s_scroll-id IS INITIAL.
      RETURN.
    ENDIF.

    CLEAR temp3.
    INSERT s_scroll-id INTO TABLE temp3.
    temp4 = |{ s_scroll-y }|.
    INSERT temp4 INTO TABLE temp3.
    temp5 = |{ s_scroll-x }|.
    INSERT temp5 INTO TABLE temp3.
    client->follow_up_action(
        val   = /z2ui5/if_client=>cs_event-scroll_to
        t_arg = temp3 ).

  ENDMETHOD.


  METHOD view_display.

    DATA t_catalog_all TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA t_catalog TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA t_blocks TYPE /z2ui5/cl_smp_app_000=>ty_t_block.
    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA show_groups TYPE abap_bool.
    DATA prev_group TYPE string.
    DATA prev_base TYPE string.
    DATA tile LIKE LINE OF t_catalog.
      DATA base TYPE string.
      DATA new_block LIKE abap_false.
          DATA head TYPE REF TO /z2ui5/cl_ui5_view_builder.
      DATA tenths TYPE /z2ui5/cl_smp_app_000=>ty_s_block-width.
      FIELD-SYMBOLS <temp6> LIKE LINE OF t_blocks.
      DATA temp7 LIKE sy-tabix.
      DATA width TYPE string.
      DATA temp5 TYPE string.
      DATA row TYPE REF TO /z2ui5/cl_ui5_view_builder.
    t_catalog_all = get_catalog( ).
    t_catalog = catalog_filter( t_catalog_all ).
    t_blocks = block_widths( t_catalog ).

    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core` ).

    " title and back button come with the custom header (render_header), not
    " with the page - a Page renders either its own header or a custom one
    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `id` v = `page` ).

    render_header( page ).
    render_sub_header( page ).

    show_groups = group_titles_needed( t_catalog ).
    prev_group = ``.
    prev_base = ``.

    LOOP AT t_catalog INTO tile.

      " a block is the category - the header without its Roman numeral - so
      " Binding I, II and III stand together and a blank line follows them
      base = header_base( tile-header ).
      new_block = abap_false.

      IF tile-group <> prev_group.

        IF show_groups = abap_true.
          " both sap.m.Title and sap.m.Text are display: inline-block, so a
          " title and the paragraph belonging to it share one line whenever
          " the paragraph happens to fit beside it - which is why the long
          " blurb of "Start here" wrapped to its own line while the three
          " shorter ones sat next to their heading. The VBox is the block
          " that stacks the two, and it carries the margins the two used to
          " carry one by one - including the begin margin the Title never
          " had, which left every heading one rem to the left of the rows,
          " the paragraph and the legend
          head = page->ele( `VBox`
              )->a( n = `class` v = `sapUiSmallMarginBegin sapUiSmallMarginEnd sapUiSmallMarginTop sapUiTinyMarginBottom` ).

          head->tag( `Title`
              )->a( n = `text`  t = tile-group
              )->a( n = `level` v = `H3` ).

          " the stage's one paragraph, on the first tile of the group only -
          " a filtered list may start the group elsewhere, and then the
          " title alone has to do
          IF tile-intro IS NOT INITIAL.
            head->tag( `Text`
                )->a( n = `text`  t = tile-intro
                )->a( n = `class` v = `sapUiTinyMarginTop` ).
          ENDIF.

        ELSE.
          " no heading that could set the first block apart from the header
          " rows above it - the block margin does it instead
          new_block = abap_true.

        ENDIF.
        prev_group = tile-group.

      ELSEIF base <> prev_base.
        new_block = abap_true.
      ENDIF.

      prev_base = base.

      " widest header of the block plus roughly one space, in 1/100 em
      temp7 = sy-tabix.
      READ TABLE t_blocks WITH KEY group = tile-group base = base ASSIGNING <temp6>.
      sy-tabix = temp7.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      tenths = ( <temp6>-width + 45 ) DIV 10.
      width = |{ tenths DIV 10 }.{ tenths MOD 10 }em|.
      IF new_block = abap_true.
        temp5 = `sapUiSmallMarginBegin sapUiSmallMarginTop`.
      ELSE.
        temp5 = `sapUiSmallMarginBegin`.
      ENDIF.
      row = page->ele( `HBox`
          )->a( n = `class`      t = temp5
          )->a( n = `alignItems` v = `Center`
          )->a( n = `wrap`       v = `Wrap` ).

      row->tag( `Link`
          )->a( n = `text`  t = tile-header
          )->a( n = `press` v = client->_event( tile-app )
          )->a( n = `width` t = width ).

      IF tile-sub IS NOT INITIAL.
        row->tag( `Text`
            )->a( n = `text` t = tile-sub ).
      ENDIF.

      " straight to the ABAP behind the sample - the tile shows what it does,
      " this shows how. External target, so the same client-side URLHELPER
      " wire as the header buttons (a Button carries no href).
      " A core:Icon, not a Button: a Button brings its own height (2rem even in
      " compact density) and would set the line height of every row - the icon
      " is as tall as the text next to it, which is what keeps the list tight
      row->ele( n = `Icon` ns = `core`
          )->a( n = `src`     v = `sap-icon://source-code`
          )->a( n = `size`    v = `0.875rem`
          )->a( n = `class`   v = `sapUiTinyMarginBegin`
          )->a( n = `tooltip` t = |{ own_prefix( ) }{ tile-app } - show the ABAP source on GitHub|
          )->a( n = `press`   v = open_url( source_url( tile ) ) ).

    ENDLOOP.

    IF t_catalog IS INITIAL.
      page->tag( `Text`
          )->a( n = `text`  v = `No sample matches the filter.`
          )->a( n = `class` v = `sapUiSmallMarginBegin` ).

    ELSE.
      " the legend of the markers some titles end in, under the list where
      " a reader who met one looks for it
      page->tag( `Text`
          )->a( n = `text`  v = c_legend
          )->a( n = `class` v = `sapUiSmallMarginBegin sapUiSmallMarginTop` ).
    ENDIF.

    " a few blank lines so the last tiles do not end glued to the page bottom
    page->ele( `VBox`
        )->a( n = `height` v = `4rem` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.


  METHOD render_header.

    " ONLY INLINE CONTROLS BELONG INTO A sap.m.Bar. Its content containers
    " became flex boxes only after 1.71: on the oldest release abap2UI5
    " supports, .sapMBarLeft/.sapMBarRight are plain absolutely positioned
    " blocks that lay their children out in normal flow, so a block-level
    " child - a ToolbarSpacer or a ToolbarSeparator, both of which render a
    " <div> - starts a new line, and everything from that line on is cut away
    " by the overflow:hidden the container carries at the bar's height of
    " 3rem. This row used to put a ToolbarSeparator between its two groups and
    " lost the documentation and GitHub icons on 1.71 because of it; the gap
    " now rides on the first icon of the second group (group_start).
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA left TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA right TYPE REF TO /z2ui5/cl_ui5_view_builder.
    bar = page->ele( `customHeader`
        )->ele( `Bar` ).

    " left: what the stock page header would render on its own
    left = bar->ele( `contentLeft` ).

    left->tag( `Button`
        )->a( n = `press`   v = client->_event_nav_app_leave( )
        )->a( n = `visible` b = client->check_app_prev_stack( )
        )->a( n = `icon`    v = `sap-icon://nav-back`
        )->a( n = `type`    v = `Transparent`
        )->a( n = `tooltip` v = `Back` ).

    left->tag( `Title`
        )->a( n = `text`  v = `abap2UI5 - Samples`
        )->a( n = `level` v = `H2` ).

    " right: the sample repositories of the abap2UI5 family, one icon each ...
    right = bar->ele( `contentRight` ).

    header_button( toolbar = right
                   icon    = `sap-icon://lightbulb`
                   name    = `Samples`
                   descr   = `binding, events, popups, tables and much more`
                   class   = cs_class-samples
                   href    = cs_url-samples
                   here    = abap_true ).

    header_button( toolbar   = right
                   icon      = `sap-icon://palette`
                   name      = `Control Samples`
                   descr     = `the UI5 Demo Kit, rebuilt with abap2UI5`
                   class     = cs_class-controls
                   class_old = cs_class-controls_old
                   href      = cs_url-controls ).

    header_button( toolbar   = right
                   icon      = `sap-icon://database`
                   name      = `Stack Samples`
                   descr     = `OData, RAP, WebSockets and the Fiori Launchpad`
                   class     = cs_class-stack
                   class_old = cs_class-stack_old
                   href      = cs_url-stack ).

    " ... and then, set apart by a wider gap, the two entries that leave the
    " system: the three icons above open an app, these open a site
    header_button( toolbar     = right
                   icon        = `sap-icon://learning-assistant`
                   name        = `Documentation`
                   descr       = `guides, tutorials and the API reference`
                   href        = cs_url-docs
                   group_start = abap_true ).

    " not source-code: that icon now belongs to the per-sample links in the list
    header_button( toolbar = right
                   icon    = `sap-icon://globe`
                   name    = `GitHub`
                   descr   = `the source code of this repository`
                   href    = cs_url-samples ).

  ENDMETHOD.


  METHOD render_sub_header.

    DATA toolbar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    toolbar = page->ele( `subHeader`
        )->ele( `OverflowToolbar` ).

    " the filter sits in the header, not above the list: it stays in place
    " while the list below it grows and shrinks
    toolbar->tag( `SearchField`
        )->a( n = `width`       v = `24rem`
        )->a( n = `search`      v = client->_event( cs_event-search )
        )->a( n = `value`       v = client->_bind( search )
        )->a( n = `id`          v = `search`
        )->a( n = `placeholder` v = `Filter samples` ).

  ENDMETHOD.


  METHOD header_button.

    DATA target TYPE string.
    DATA hint   TYPE string.
    DATA color  TYPE string.
    DATA press  TYPE string.

    DATA tooltip TYPE string.
        DATA temp6 TYPE string_table.
    DATA temp8 TYPE string.
    DATA css_class LIKE temp8.
    tooltip = |{ name } - { descr }|.

    IF here = abap_true.

      " where you are: the entry stays, so every overview shows the same row,
      " but there is nowhere to go - and no press
      hint  = |{ tooltip } - you are here|.
      color = cs_color-inactive.

    ELSE.

      color = cs_color-active.

      IF class IS NOT INITIAL AND class_installed( own_prefix( ) && class ) = abap_true.
        target = class.

      ELSEIF class_old IS NOT INITIAL AND class_installed( own_prefix( ) && class_old ) = abap_true.
        target = class_old.

      ENDIF.

      IF target IS NOT INITIAL.

        " installed on this system: jump right into it, the back button returns
        hint  = tooltip.
        " the press is one of three wires and is only added when set, since
        " press="" is no handler (see below) - so it is captured, not inlined
        " abap2ui5lint-disable-next-line client-handle-capture -- the press is added only when set, see above
        press = client->_event( val = cs_event-nav arg = target ).

      ELSEIF class IS INITIAL.

        " no CLASS to look for: the documentation and GitHub entries are no
        " destination inside the system to begin with, they open their site
        hint  = tooltip.
        press = open_url( href ).

      ELSE.

        " a repository that is not on this system is a normal, active entry -
        " the press says what is missing and where to get it (install_display),
        " instead of dropping the user on GitHub without a word
        hint  = |{ tooltip } - not installed on this system|.
        CLEAR temp6.
        INSERT class INTO TABLE temp6.
        INSERT href INTO TABLE temp6.
        INSERT name INTO TABLE temp6.
        press = client->_event( val   = cs_event-install
                                t_arg = temp6 ).

      ENDIF.

    ENDIF.

    " a core:Icon, not a Button: on 1.71 a Button cannot carry a colour - the
    " coloured sap.m.ButtonType values (Critical, Neutral, ...) are 1.73+ - and
    " the colour is what separates the active entries from the ONE inactive
    " one, the overview you are already in. Everything else is active, whether
    " its repository is on this system or not. The class name doubles as the
    " icon id, so install_display( ) can anchor its popover to the icon pressed
    " the wider begin margin is what sets the second group of the row apart -
    " a margin rather than a separator control, see render_header( )
    IF group_start = abap_true.
      temp8 = `sapUiMediumMarginBegin sapUiTinyMarginEnd`.
    ELSE.
      temp8 = `sapUiTinyMarginBeginEnd`.
    ENDIF.
    css_class = temp8.

    toolbar->tag( n = `Icon` ns = `core`
        )->a( n = `src`     t = icon
        )->a( n = `size`    v = `1.125rem`
        )->a( n = `class`   t = css_class
        )->a( n = `tooltip` t = hint ).

    " a( ) writes on the element just added, and an EMPTY attribute would be
    " rendered as one - id="" is not a control id, color="" is not a valid
    " IconColor and press="" is not a handler, so the three optional ones are
    " added only when they carry something. The documentation and GitHub
    " entries have no class, and the entry you are standing on has no press.
    IF class IS NOT INITIAL.
      toolbar->a( n = `id` t = class ).
    ENDIF.

    IF color IS NOT INITIAL.
      toolbar->a( n = `color` t = color ).
    ENDIF.

    IF press IS NOT INITIAL.
      toolbar->a( n = `press` v = press ).
    ENDIF.

  ENDMETHOD.


  METHOD install_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    view->ele( `Popover`
        )->a( n = `title`        t = |{ name } - not installed|
        )->a( n = `placement`    v = `Bottom`
        )->a( n = `contentWidth` v = `26rem`
        )->ele( `VBox`
            )->a( n = `class` v = `sapUiSmallMargin`
            )->tag( `Text`
                )->a( n = `text` t = |This system does not have { name } installed, so there is no app to jump to. | &&
                     |Install the repository with abapGit, then this icon opens it right here.|
            )->tag( `Link`
                )->a( n = `text`   v = href
                )->a( n = `target` v = `_blank`
                )->a( n = `href`   v = href
                )->a( n = `class`  v = `sapUiSmallMarginTop` ).

    client->popover_display( xml   = view->stringify( )
                             by_id = anchor ).

  ENDMETHOD.


  METHOD open_url.

    " REDIRECT takes a { URL, NEW_WINDOW } object literal - NEW_WINDOW true is
    " what target="_blank" does on a Link
    DATA temp9 TYPE string_table.
    DATA temp8 LIKE LINE OF temp9.
    CLEAR temp9.
    INSERT `REDIRECT` INTO TABLE temp9.
    temp8 = |\{ URL: '{ href }', NEW_WINDOW: true \}|.
    INSERT temp8 INTO TABLE temp9.
    result = client->follow_up_action(
        val   = /z2ui5/if_client=>cs_event-urlhelper
        t_arg = temp9 ).

  ENDMETHOD.


  METHOD source_url.

    " GitHub holds the class under its name in this repository
    result = |{ cs_url-samples }/blob/main/{ tile-path }/z2ui5_{ tile-app }.clas.abap|.

  ENDMETHOD.


  METHOD class_installed.

    " Is the class ON this system - the same question the framework's start
    " page asks (z2ui5_cl_ui5_util_context=>rtti_check_class_exists), and
    " deliberately NOT "can it be instantiated". CREATE OBJECT was the check
    " here, and it answers a far bigger question than the header has: it loads
    " the whole class pool of the OTHER repository's overview app together with
    " everything that pool statically references, and runs its constructor.
    " Every failure in there - a helper class of that repository the release
    " cannot activate, a repository that landed on the system only in part -
    " came back as "not installed on this system", so the icon offered the
    " abapGit link for a repository that is sitting right there and refused to
    " navigate into it.
    " Existence is what this row has to decide. Whether the app then starts is
    " app_call( )'s question, and since the silent catch there is gone, a jump
    " that cannot happen says why instead of doing nothing.
    " The name has to be upper case - the repository stores it that way, and
    " the class constants above follow the repository's lower-case spelling rule.
    DATA name TYPE string.
    name = to_upper( val ).

    TRY.
        cl_abap_classdescr=>describe_by_name( EXPORTING  p_name         = name
                                              EXCEPTIONS type_not_found = 1 ).
        IF sy-subrc = 0.
          result = abap_true.
        ENDIF.

      CATCH cx_root ##CATCH_ALL.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.


  METHOD own_prefix.

    " z2ui5_ - or, in an installation renamed into another namespace (npm run
    " rename), the customer name or namespace that took its place: the part of
    " this class's own name in front of CL_SMP_APP_000. Every class name this
    " app starts or looks up is written without it, because the rename
    " rewrites references and never a literal.
    DATA name TYPE string.
    name = substring_after( val = cl_abap_classdescr=>get_class_name( me ) sub = `=` ).
    result = to_lower( substring_before( val = name sub = `CL_SMP_APP_000` ) ).

  ENDMETHOD.


  METHOD get_catalog.

    DATA temp11 TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp13 TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp17 TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA temp18 LIKE LINE OF temp17.
    DATA temp19 TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp21 TYPE /z2ui5/cl_smp_app_000=>ty_t_tile.
    DATA temp22 LIKE LINE OF temp21.
    CLEAR temp11.
    temp12-group = `Start here`.
    temp12-header = `Basics I`.
    temp12-sub = `Hello World, the Smallest App`.
    temp12-keywords = `hello world smallest first app minimal start here template`.
    temp12-intro = `The ones to read first, in order. One class, one view, one roundtrip - the shape every other sample in this repository grows from, plus the developer tools you will open when something does not render.`.
    temp12-path = `src`.
    temp12-app = `cl_smp_app_493`.
    INSERT temp12 INTO TABLE temp11.
    temp12-group = `Start here`.
    temp12-header = `Basics II`.
    temp12-sub = `Data Binding: Input and Button`.
    temp12-keywords = `binding _bind model attribute value input button roundtrip messagebox serialize`.
    temp12-intro = ``.
    temp12-path = `src`.
    temp12-app = `cl_smp_app_494`.
    INSERT temp12 INTO TABLE temp11.
    temp12-group = `Start here`.
    temp12-header = `Basics III`.
    temp12-sub = `Lifecycle: Init, Event, Navigated`.
    temp12-keywords = `lifecycle roundtrip main dispatcher state serialize check_on_init check_on_event check_on_navigated nav_app_call`.
    temp12-intro = ``.
    temp12-path = `src`.
    temp12-app = `cl_smp_app_495`.
    INSERT temp12 INTO TABLE temp11.
    temp12-group = `Start here`.
    temp12-header = `Basics IV`.
    temp12-sub = `Events, Views and Roundtrips`.
    temp12-keywords = `roundtrip restart second view uncaught error controller basics check_on_navigated get`.
    temp12-intro = ``.
    temp12-path = `src`.
    temp12-app = `cl_smp_app_004`.
    INSERT temp12 INTO TABLE temp11.
    temp12-group = `Start here`.
    temp12-header = `Basics V`.
    temp12-sub = `The Developer Tools (Ctrl+F12)`.
    temp12-keywords = `developer tools devtools ctrl f12 debug inspect payload previous request response view xml view model source code log error adt export`.
    temp12-intro = ``.
    temp12-path = `src`.
    temp12-app = `cl_smp_app_496`.
    INSERT temp12 INTO TABLE temp11.
    temp12-group = `Start here`.
    temp12-header = `Basics VI`.
    temp12-sub = `Unit Tests for the App Logic`.
    temp12-keywords = `unit test abapunit testclasses assert testable logic method`.
    temp12-intro = ``.
    temp12-path = `src`.
    temp12-app = `cl_smp_app_503`.
    INSERT temp12 INTO TABLE temp11.
    temp12-group = `Start here`.
    temp12-header = `Basics VII`.
    temp12-sub = `Translatable Texts (Text Elements)`.
    temp12-keywords = `translation i18n text element text symbol textpool language message class multi language`.
    temp12-intro = ``.
    temp12-path = `src`.
    temp12-app = `cl_smp_app_519`.
    INSERT temp12 INTO TABLE temp11.
    result = temp11.

    CLEAR temp13.
    temp13 = result.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `A View Built From RTTI, No Field Named`.
    temp14-keywords = `rtti generic view runtime columns get_components describe_by_data no field name itab structure column cell binding`.
    temp14-intro = `How an ABAP field becomes something a user reads and edits: binding an attribute, the types that convert it, formatters, and views built from data rather than written out.`.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_497`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Currency Amounts (sap.ui.model.type.Currency)`.
    temp14-keywords = `amount decimals leading zeros number format _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_067`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Dynamic Table Typed at Runtime (RTTI)`.
    temp14-keywords = `generic data reference create data ddic dynamic itab rtti handle selkz`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_061`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Expression Binding, Types and Composite Parts`.
    temp14-keywords = `formatter parts conditional regexp visible enabled syntax _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_027`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Literal Text Beside a Binding (escape_literal)`.
    temp14-keywords = `literal text escape curly brace user input title mixed binding escape_literal`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_558`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Model setSizeLimit for Large Tables (A)`.
    temp14-keywords = `combobox jsonmodel size limit large itab 100 entries set_size_limit`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_071`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Omit Initial Values`.
    temp14-keywords = `binding omit initial default property absent omit_initial omit_initial_paths ratingindicator maxvalue enabled boolean`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_507`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Path Only (_bind_path)`.
    temp14-keywords = `binding path only bare path _bind_path expression binding sorter binding info composed raw string`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_508`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Pre-serialized JSON (json)`.
    temp14-keywords = `binding json string spliced model node object array pre-serialized _bind json = abap_true no abap type`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_509`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Single Table Cell (tab_index)`.
    temp14-keywords = `cell input internal table row field level`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_144`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Structure Fields and INCLUDEs`.
    temp14-keywords = `structure component include flat form level`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_166`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Binding`.
    temp14-sub = `Types for Integer, Decimal, Date and Time`.
    temp14-keywords = `type conversion sum amount number field`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_047`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Formatter`.
    temp14-sub = `ABAP Date and Time Strings (DATS/TIMS)`.
    temp14-keywords = `dats tims conversion initial date 00000000 sy-datum _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_450`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Formatter`.
    temp14-sub = `Date Object for the DatePicker`.
    temp14-keywords = `datepicker datevalue javascript date object iso _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_457`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Formatter`.
    temp14-sub = `Date Objects for the PlanningCalendar`.
    temp14-keywords = `planningcalendar appointment javascript date object iso _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_456`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Formatter`.
    temp14-sub = `Inline Icons in a Text`.
    temp14-keywords = `icon glyph placeholder text status expandinlineicons _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_466`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Formatter`.
    temp14-sub = `When Not to Use One: Compute in ABAP`.
    temp14-keywords = `no formatter computed backend thin frontend prepare`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_453`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Templating`.
    temp14-sub = `Dynamic Content in a Nested View`.
    temp14-keywords = `xml templating xmlpreprocessor template:repeat meta model metamodel metadata driven dynamic columns nested view nest_view_display re-render refresh _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_176`.
    INSERT temp14 INTO TABLE temp13.
    temp14-group = `Get your data on screen`.
    temp14-header = `Templating`.
    temp14-sub = `Metadata-Driven Table and Form`.
    temp14-keywords = `xml templating xmlpreprocessor template:repeat template:if template:elseif template:with meta model metamodel metadata driven dynamic columns form nested repeat startindex length _bind_path`.
    temp14-intro = ``.
    temp14-path = `src`.
    temp14-app = `cl_smp_app_173`.
    INSERT temp14 INTO TABLE temp13.
    result = temp13.

    CLEAR temp15.
    temp15 = result.
    temp16-group = `Show many rows`.
    temp16-header = `Grid Table`.
    temp16-sub = `10,000 Rows in Pages, Search and Sort on Server`.
    temp16-keywords = `large table paging pages page buttons first previous next last offset skip top up to rows link grid table lazy loading odata server sort server filter search 10000 rows`.
    temp16-intro = `Internal tables on screen - the responsive table, the grid table for large sets, lists and trees - with growing, selection, editing and everything a row can carry.`.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_547`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Grid Table`.
    temp16-sub = `Collapsible Subtotals in a TreeTable (A)`.
    temp16-keywords = `tree table treetable subtotal grand total group sum currency hierarchy collapse expand arraynames expandtolevel collapseall control_by_id rowsettings _bind_path`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_545`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Grid Table`.
    temp16-sub = `Copy & Paste, CellSelector (UI5 1.119+) (A)`.
    temp16-keywords = `clipboard copy paste cellselector copyprovider pasteprovider excel spreadsheet grid control_by_id`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_538`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Grid Table`.
    temp16-sub = `Events on Cell Level`.
    temp16-keywords = `cell enter row index event grid alv`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_160`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Grid Table`.
    temp16-sub = `Full Example with sap.ui.table`.
    temp16-keywords = `grid alv dynamicpage column row action currency search sort filter`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_070`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Grid Table`.
    temp16-sub = `Keep Column Filters on Refresh (C)`.
    temp16-keywords = `column filter reset refresh uitableext grid alv`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_143`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Grid Table`.
    temp16-sub = `Subtotals and Grand Total per Currency`.
    temp16-keywords = `grid table subtotal grand total group sum currency rowsettings writetodom`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_544`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `List`.
    temp16-sub = `Filter and Sort the Binding from ABAP (A)`.
    temp16-keywords = `binding_call getbinding sorter filter follow_up_action`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_454`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `List`.
    temp16-sub = `Live Filter on the Client, No Roundtrip (A)`.
    temp16-keywords = `binding_call live search client side no roundtrip filter`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_455`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `List`.
    temp16-sub = `StandardListItem, Highlight and Events`.
    temp16-keywords = `sap.m.list standardlistitem highlight infostate press selection`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_048`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `10,000 Rows, More on Demand, Server Search and Sort`.
    temp16-keywords = `large table paging more button load more page offset skip top up to rows row press details lazy loading odata server sort server filter search 10000 rows selection`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_546`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Copy Options of the CopyProvider (UI5 1.119+) (A)`.
    temp16-keywords = `clipboard copy cellselector copyprovider copysparse copypreference template spreadsheet control_by_id`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_539`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Drag and Drop Rows (A)`.
    temp16-keywords = `dnd dragdropinfo reorder rows move`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_459`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Editable Cells, Add and Delete Rows`.
    temp16-keywords = `edit input add row delete multiselect toolbar _bind_path`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_011`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Filter Rows in the Backend`.
    temp16-keywords = `filter server side form growing where`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_045`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Large Table with Growing and ScrollContainer`.
    temp16-keywords = `growing 10000 rows sticky toolbar sort performance`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_006`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Live Search over a Large Table`.
    temp16-keywords = `live search table filter keystroke roundtrip busy indicator overlay check_queue_last check_no_busy typing`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_059`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Refused Cell Values (t_model_skipped)`.
    temp16-keywords = `table edit refused cell conversion error t_model_skipped valuestate packed price integer nested row_parent`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_504`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Search in the Backend (SearchField)`.
    temp16-keywords = `search go enter server side where`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_053`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Table`.
    temp16-sub = `Selection Modes: Single and Multi Select`.
    temp16-keywords = `selectionmode none single multi segmentedbutton checkbox`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_019`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Tree`.
    temp16-sub = `Drag and Drop Nodes (A,C)`.
    temp16-keywords = `dnd move node hierarchy binding context`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_461`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Tree`.
    temp16-sub = `Editable Nodes with CustomTreeItem (C)`.
    temp16-keywords = `customtreeitem rename input binding write back`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_463`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Tree`.
    temp16-sub = `Inside a Dialog (C)`.
    temp16-keywords = `popup expand state hierarchy nodes popup_display`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_462`.
    INSERT temp16 INTO TABLE temp15.
    temp16-group = `Show many rows`.
    temp16-header = `Tree`.
    temp16-sub = `Nested ABAP Table in a sap.m.Tree`.
    temp16-keywords = `hierarchy nodes nested json items`.
    temp16-intro = ``.
    temp16-path = `src`.
    temp16-app = `cl_smp_app_460`.
    INSERT temp16 INTO TABLE temp15.
    result = temp15.

    CLEAR temp17.
    temp17 = result.
    temp18-group = `Talk to the user`.
    temp18-header = `AI`.
    temp18-sub = `Chat Assistant with FeedInput and FeedListItem (A)`.
    temp18-keywords = `ai llm chat assistant chatbot prompt conversation feedinput feedlistitem busy start_timer`.
    temp18-intro = `The other direction: events arriving from the view, messages and message boxes going back, the popups, popovers and menus that ask before something happens - and an assistant that answers back.`.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_540`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `AI`.
    temp18-sub = `Explain This Data in a DynamicSideContent Panel (A)`.
    temp18-keywords = `ai llm assistant chat explain summary insight outlier table selection dynamicsidecontent start_timer`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_541`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Control Objects in t_arg (FacetFilter)`.
    temp18-keywords = `facetfilter filter object marshalling selected items`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_197`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Custom Data Attached to Controls`.
    temp18-keywords = `customdata data app namespace attach control list template t_arg`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_536`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Debounce a Per-Keystroke Wire (debounce_ms)`.
    temp18-keywords = `livechange keystroke typing delay pause throttle search roundtrip debounce_ms check_queue_last s_ctrl`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_555`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Expressions, Formatters and Literals in t_arg`.
    temp18-keywords = `argument expression formatter object literal row context t_arg require`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_537`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Extra Arguments with t_arg`.
    temp18-keywords = `argument parameter payload event data fixed value`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_167`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Keep the Last Keystroke with check_queue_last`.
    temp18-keywords = `livechange keystroke queue busy roundtrip dropped event check_queue_last s_ctrl`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_511`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Keyboard Shortcuts, Ctrl+S (A)`.
    temp18-keywords = `shortcut hotkey ctrl key combination keyboard_shortcut`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_471`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Link with preventDefault`.
    temp18-keywords = `link href default action check_prevent_default`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_472`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Literal Arguments (check_arg_literal)`.
    temp18-keywords = `event argument literal quoted expression evaluated check_arg_literal t_arg data binding syntax dollar brace _bind_path`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_506`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Prevent Default per Column`.
    temp18-keywords = `grid table sort column prevent default expression prevent_default_expr backend sort client sort per column`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_505`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Event`.
    temp18-sub = `Read a Control in Another View Slot (slotValue) (A)`.
    temp18-keywords = `slot dialog control value getter id unbound textpath slotvalue slotbyid popup_display popup_close`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_559`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Menu`.
    temp18-sub = `Full Path of the Selected Item (A)`.
    temp18-keywords = `menuitem nested submenu textpath controller path control_global`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_473`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Menu`.
    temp18-sub = `Menu as Popover with core:require`.
    temp18-keywords = `menu menuitem popover button messagetoast require module popover_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_163`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `Message Model and MessageManager (C)`.
    temp18-keywords = `messagemanager validation target field state central model _bind_path`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_467`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessageBox for Any Data`.
    temp18-keywords = `messagebox details table structure tree object reference escape limit action onclose message_box_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_502`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessageBox from SY, BAPIRET2 or Exception`.
    temp18-keywords = `t100 message class number exception cx_root error abend message_box_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_008`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessageBox via the Global Object (A)`.
    temp18-keywords = `messagebox global object control_global follow_up_action options icon contentwidth textdirection closeonnavigation dependenton actions onclose`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_512`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessageBox, Types and Custom Actions`.
    temp18-keywords = `confirm warning error success information dialog action icon onclose message_box_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_382`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessagePopover URL Policy (A)`.
    temp18-keywords = `url policy link security validator relative allow deny control_by_id`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_474`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessageToast via the Global Object (A)`.
    temp18-keywords = `toast notification global object control_global follow_up_action options duration position animation anchor collision class css template`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_381`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessageToast, Duration and Close Event`.
    temp18-keywords = `toast notification saved confirm duration milliseconds onclose closed event message_toast_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_557`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Message`.
    temp18-sub = `MessageView and MessagePopover (A)`.
    temp18-keywords = `messagepopover messageitem dialog grouped message list popup_close popup_display popover_close popover_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_452`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popover`.
    temp18-sub = `Basic Example with Placement`.
    temp18-keywords = `placement anchor button confirm cancel popover_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_026`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popover`.
    temp18-sub = `Open from a Table Row (A)`.
    temp18-keywords = `list report dynamicpage row link details table popover slot cs_view focus control_by_id popover_display popover_close`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_052`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popover`.
    temp18-sub = `Open Together with the View Build`.
    temp18-keywords = `initial render one roundtrip anchor button popover_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_490`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popover`.
    temp18-sub = `QuickView Contact Card`.
    temp18-keywords = `quickview contact card links grouped fields popover_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_109`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popover`.
    temp18-sub = `Select from a List`.
    temp18-keywords = `list selection placement anchor pick popover_display popover_destroy`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_081`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popover`.
    temp18-sub = `Toggle by ID (toggleBy) (A)`.
    temp18-keywords = `toggleby open close control_by_id whitelisted`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_465`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popup`.
    temp18-sub = `Dialog inside a Dialog`.
    temp18-keywords = `nested stack popup in popup second dialog popup_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_161`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popup`.
    temp18-sub = `Edit a Row in a Second App`.
    temp18-keywords = `table edit row popup app nav_app_call get_app_prev add delete save master detail`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_500`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popup`.
    temp18-sub = `Element Binding to the Selected Row (A)`.
    temp18-keywords = `element binding relative path aggregation dialog row bind_element bindelement popup_close popup_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_470`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popup`.
    temp18-sub = `Navigate between Dialogs (NavContainer) (A)`.
    temp18-keywords = `navcontainer dialog pages back forward icontabbar control_by_id popup_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_170`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popup`.
    temp18-sub = `Value Help: Suggestions and F4 Dialog`.
    temp18-keywords = `f4 search help suggestion input dialog select popup_display`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_009`.
    INSERT temp18 INTO TABLE temp17.
    temp18-group = `Talk to the user`.
    temp18-header = `Popup`.
    temp18-sub = `Ways to Open a Dialog (A)`.
    temp18-keywords = `dialog sub app destroy rerender background view popup_display popup_destroy view_destroy nav_app_call popup_close`.
    temp18-intro = ``.
    temp18-path = `src`.
    temp18-app = `cl_smp_app_012`.
    INSERT temp18 INTO TABLE temp17.
    result = temp17.

    CLEAR temp19.
    temp19 = result.
    temp20-group = `Move through the app`.
    temp20-header = `Focus`.
    temp20-sub = `Focus a Table Cell by Column and Row (A)`.
    temp20-keywords = `table cell column row aggregation set_focus`.
    temp20-intro = `More than one view and more than one app: navigation and app calls, views nested inside views, and the small things that decide where the user is looking - focus, scrolling, a timer.`.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_421`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Focus`.
    temp20-sub = `Jump to the Next Input on Enter (A)`.
    temp20-keywords = `cursor enter tab next field form set_focus`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_189`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Focus`.
    temp20-sub = `Set Focus and Select Text in an Input (A)`.
    temp20-keywords = `cursor set_focus selection position textfield s_focus read back enter`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_133`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Hash`.
    temp20-sub = `App State, Bookmark and Share (A)`.
    temp20-keywords = `app state url bookmark share clipboard copy link restore deep link reload app_state_set_active app_state_get_href sap-iapp-state sap-xapp-state switch off event form clipboard_copy`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_498`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Hash`.
    temp20-sub = `App-Owned Routing (#/detail) (A)`.
    temp20-keywords = `routing hash url page browser back forward history deep link reload hash_set hash_replace hash_back hash_attach_changed navcontainer router onnavback follow_up_action event form control_by_id`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_499`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Hash`.
    temp20-sub = `Routing Mode FRESH (a New Instance) (A)`.
    temp20-keywords = `routing mode fresh default off navigation restart new instance nav_app_call hash_routing`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_468`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Hash`.
    temp20-sub = `Routing Mode KEEP (Back to the State) (A)`.
    temp20-keywords = `routing mode keep navigation state preserved back nav_app_call hash_routing`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_480`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Call and Leave Apps (nav_app_call)`.
    temp20-keywords = `nav_app_call nav_app_leave sub app stack call back`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_024`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Data Loss Protection on Leaving (A,C)`.
    temp20-keywords = `dirty unsaved changes leave confirmation warning set_focus popup_display popup_close`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_279`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Messages Across a Navigation (keep_messages)`.
    temp20-keywords = `toast message lost dropped survive saved confirmation keep_messages get_app_prev nav_app_call`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_552`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Page Transitions (view_display transition) (A)`.
    temp20-keywords = `transition animation slide fade flip navcontainer transition_back nav_app_leave nav_app_call hash_routing`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_531`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Return Data and Events to the Caller`.
    temp20-keywords = `r_data r_event_data nav_app_leave result return event payload nav_app_call`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_488`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Return Several Levels Up (get_app)`.
    temp20-keywords = `stack level draft id wizard jump several s_draft get_app get_app_prev nav_app_leave nav_app_call check_on_nav_back`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_554`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Tag a Call (get_nav_tag, check_on_nav_back)`.
    temp20-keywords = `tag purpose return result caller editor get_nav_tag check_on_nav_back check_nav_pending get_app_prev nav_app_call`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_551`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Navigation`.
    temp20-sub = `Uncaught Error and Error Popup`.
    temp20-keywords = `exception dump error handling debugtool restart retry`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_464`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Nested View`.
    temp20-sub = `Basic Example (nest_view_display)`.
    temp20-keywords = `nest_view_display rerender model refresh sub view`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_065`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Nested View`.
    temp20-sub = `Destroy and Target a Slot (A)`.
    temp20-keywords = `nested view destroy nest_view_destroy nest2_view_destroy slot scope cs_view nested nested2 control_by_id focus nest_view_display nest2_view_display`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_510`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Nested View`.
    temp20-sub = `Embed Another App's View`.
    temp20-keywords = `sub app class embed instantiate another app rtti nest_view_display`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_104`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Nested View`.
    temp20-sub = `Master-Detail with FlexibleColumnLayout`.
    temp20-keywords = `fcl master detail list report two column split nest_view_display`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_097`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Nested View`.
    temp20-sub = `Three Columns with FlexibleColumnLayout`.
    temp20-keywords = `fcl three column detail detail deep navigation nest_view_display nest2_view_display`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_098`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Scroll`.
    temp20-sub = `Scroll a Control into View (A)`.
    temp20-keywords = `scroll_into_view control id validation jump`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_363`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Scroll`.
    temp20-sub = `Scroll to a Pixel Position (A)`.
    temp20-keywords = `position pixel scroll_to restore refresh toolbar`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_362`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Timer`.
    temp20-sub = `Declared Timer (timer_set, timer_stop)`.
    temp20-keywords = `polling interval auto refresh repeating tick timer_set timer_stop no_busy nav_app_call`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_549`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Timer`.
    temp20-sub = `Progress Indicator during a Backend Call (A)`.
    temp20-keywords = `progressindicator busy wait long running backend start_timer _bind_path`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_064`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Timer`.
    temp20-sub = `Refresh the View Every n Seconds (A)`.
    temp20-keywords = `interval polling auto refresh follow_up_action seconds start_timer`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_028`.
    INSERT temp20 INTO TABLE temp19.
    temp20-group = `Move through the app`.
    temp20-header = `Timer`.
    temp20-sub = `Repeating Timer and stop_timer (A)`.
    temp20-keywords = `stopwatch repeat interval poll cancel pause follow_up_action start_timer stop_timer`.
    temp20-intro = ``.
    temp20-path = `src`.
    temp20-app = `cl_smp_app_550`.
    INSERT temp20 INTO TABLE temp19.
    result = temp19.

    CLEAR temp21.
    temp21 = result.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Copy to Clipboard (A)`.
    temp22-keywords = `clipboard paste copy text area clipboard_copy`.
    temp22-intro = `Where an app stops being only a view: the browser it runs in, the device it runs on, files in and out, custom CSS, and driving a control from the backend by its id.`.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_325`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Keyboard Layout of an Input (inputmode) (C)`.
    temp22-keywords = `inputmode soft keyboard numeric keypad barcode scanner mobile inputext bound property`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_516`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Local and Session Storage (A,C)`.
    temp22-keywords = `localstorage sessionstorage persist store_data offline`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_327`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Logout from the Client (A)`.
    temp22-keywords = `logoff signout icf session end fiori launchpad system_logout`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_361`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Open a URL in a New Tab (A)`.
    temp22-keywords = `url window open_new_tab link target`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_073`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Open Mail, Phone and SMS Links (A)`.
    temp22-keywords = `mailto tel sms urlhelper redirect native link`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_316`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Reload the Page (A)`.
    temp22-keywords = `reload refresh restart location_reload url`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_492`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Scan Field with Submit (InputExt) (A,C)`.
    temp22-keywords = `barcode scanner scan field submit enter soft keyboard none inputext focus warehouse set_focus`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_530`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Set the Tab Favicon (A)`.
    temp22-keywords = `favicon icon tab image data uri set_favicon`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_491`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Browser`.
    temp22-sub = `Set the Tab Title (A)`.
    temp22-keywords = `document.title tab caption headline set_title`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_125`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `Aggregation Item by Index (A)`.
    temp22-keywords = `carousel aggregation item index clone template setactivepage positional control_by_id`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_514`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `Expand a Panel by ID (setExpanded) (A)`.
    temp22-keywords = `panel collapse expand setexpanded control_by_id whitelisted`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_448`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `HTML Page with sapevent Links (C)`.
    temp22-keywords = `html iframe document report page sapevent link form post cl_gui_html_viewer htmlframe custom control`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_556`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `Inline CSS on a Control (css) (A)`.
    temp22-keywords = `css inline style background color opacity control_by_id dom node no property`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_513`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `MultiInput with Tokens (C)`.
    temp22-keywords = `multiinput token tokens suggestion custom control`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_078`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `Open the PDF Viewer by ID (A)`.
    temp22-keywords = `pdfviewer pdf document viewer popup control_by_id whitelisted`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_449`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `Register an Icon Font (A)`.
    temp22-keywords = `icon font registerfont iconpool tnt collection glyph missing control_global start_timer`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_518`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `Switch NavContainer Page by ID (A)`.
    temp22-keywords = `navcontainer icontabbar icontabheader page switch control_by_id whitelisted`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_088`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `The Global Busy Indicator (A)`.
    temp22-keywords = `busy indicator global control_global show hide blocking wait spinner long running start_timer`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_515`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Control Behaviour`.
    temp22-sub = `Wizard with Steps (A)`.
    temp22-keywords = `wizard step branching discardprogress setnextstep control_by_id`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_202`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `CSS`.
    temp22-sub = `Color Table Cells from the Backend`.
    temp22-keywords = `color background conditional formatting style data attribute`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_305`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `CSS`.
    temp22-sub = `FlexBox Layouts with Custom Classes`.
    temp22-keywords = `flexbox layout responsive navigation tile panel popover_display`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_255`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `CSS`.
    temp22-sub = `Ship Your Own CSS with the View`.
    temp22-keywords = `style stylesheet inline html class own design`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_050`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `CSS`.
    temp22-sub = `Style by Data with CustomData writeToDom`.
    temp22-keywords = `customdata writetodom data attribute selector marker test anchor`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_535`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Device`.
    temp22-sub = `Camera, Take Photos (C)`.
    temp22-keywords = `camera photo picture webcam capture facing mode _bind_path`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_306`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Device`.
    temp22-sub = `Content Density, Cozy for Touch and Scanners (A)`.
    temp22-keywords = `density cozy compact touch scanner handheld tablet set_content_density`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_548`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Device`.
    temp22-sub = `Device Model: Phone, Tablet, Desktop (A)`.
    temp22-keywords = `sap.ui.device responsive orientation resize media model popup_close popup_display`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_445`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Device`.
    temp22-sub = `Frontend Info: UI5 Version, Theme, OS, Browser`.
    temp22-keywords = `client info ui5 version theme os user agent device cs_device browser orientation constants`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_122`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `Device`.
    temp22-sub = `Geolocation from the Browser (C)`.
    temp22-keywords = `gps position latitude longitude altitude location`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_120`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `File`.
    temp22-sub = `Download to the Browser (A)`.
    temp22-keywords = `export save base64 attachment xstring document download_b64_file`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_186`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `File`.
    temp22-sub = `Upload to the Backend (C)`.
    temp22-keywords = `fileuploader base64 attachment import picture document`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_074`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `File`.
    temp22-sub = `Upload with an UploadSet (C)`.
    temp22-keywords = `uploadset upload drag drop multiple files base64 attachment uploadsetext companion`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_517`.
    INSERT temp22 INTO TABLE temp21.
    temp22-group = `Reach outside the view`.
    temp22-header = `File`.
    temp22-sub = `ZIP and CSV Download with cl_abap_zip (A)`.
    temp22-keywords = `zip cl_abap_zip csv export download_b64_file base64 xstring utf-8 itab`.
    temp22-intro = ``.
    temp22-path = `src`.
    temp22-app = `cl_smp_app_542`.
    INSERT temp22 INTO TABLE temp21.
    result = temp21.

  ENDMETHOD.


  METHOD catalog_filter.
    DATA pattern TYPE string.
    DATA tile LIKE LINE OF t_catalog.

    IF search IS INITIAL.
      result = t_catalog.
      RETURN.
    ENDIF.

    pattern = to_upper( search ).
    LOOP AT t_catalog INTO tile.

      IF to_upper( |{ tile-header } { tile-sub } { tile-keywords } { own_prefix( ) }{ tile-app }| ) CS pattern.
        INSERT tile INTO TABLE result.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD block_widths.

    FIELD-SYMBOLS <block> LIKE LINE OF result.

    DATA tile LIKE LINE OF t_catalog.
      DATA base TYPE string.
        DATA temp23 TYPE /z2ui5/cl_smp_app_000=>ty_s_block.
      DATA width TYPE i.
    LOOP AT t_catalog INTO tile.

      base = header_base( tile-header ).
      UNASSIGN <block>.
      READ TABLE result WITH KEY group = tile-group base = base ASSIGNING <block>.

      IF <block> IS NOT ASSIGNED.
        CLEAR temp23.
        temp23-group = tile-group.
        temp23-base = base.
        INSERT temp23 INTO TABLE result ASSIGNING <block>.
      ENDIF.

      width = header_width( tile-header ).

      IF width > <block>-width.
        <block>-width = width.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD header_width.

    " estimated render width in 1/100 em, weighted per character class
    DATA off TYPE i.
      DATA char TYPE string.
      DATA temp24 TYPE i.
    off = 0.
    WHILE strlen( header ) > off.

      char = substring( val = header
                              off = off
                              len = 1 ).
      IF char CA `MW`.
        temp24 = 95.
      ELSEIF char CA `mw`.
        temp24 = 80.
      ELSEIF char CA `ijltfrI. -`.
        temp24 = 35.
      ELSEIF char CA `ABCDEFGHJKLNOPQRSTUVXYZ`.
        temp24 = 75.
      ELSE.
        temp24 = 55.
      ENDIF.
      result = result + temp24.
      off = off + 1.

    ENDWHILE.

  ENDMETHOD.


  METHOD header_base.
    DATA words TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA n TYPE i.
    FIELD-SYMBOLS <temp25> LIKE LINE OF words.
    DATA temp26 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF words.
    DATA temp10 LIKE sy-tabix.

    result = header.
    SPLIT header AT ` ` INTO TABLE words.
    n = lines( words ).

    IF n > 1.
      temp26 = sy-tabix.
      READ TABLE words INDEX n ASSIGNING <temp25>.
      sy-tabix = temp26.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF n > 1 AND <temp25> IS NOT INITIAL.
      temp10 = sy-tabix.
      READ TABLE words INDEX n ASSIGNING <temp9>.
      sy-tabix = temp10.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF n > 1 AND <temp25> IS NOT INITIAL AND <temp9> CO `IVXLCDM`.

      DELETE words INDEX n.
      result = concat_lines_of(
          table = words
          sep   = ` ` ).

    ENDIF.

  ENDMETHOD.


  METHOD group_titles_needed.

    " A group heading only tells the reader something when there is more than
    " one group to tell apart - a filter that leaves one stage, or a single
    " stage in the tree, would just repeat the page title, so it is left out.
    DATA first_group TYPE string.
    DATA tile LIKE LINE OF t_catalog.
    LOOP AT t_catalog INTO tile.

      IF sy-tabix = 1.
        first_group = tile-group.

      ELSEIF tile-group <> first_group.
        result = abap_true.
        RETURN.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
