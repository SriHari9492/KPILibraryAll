<%@ Page Language="vb" AutoEventWireup="false"   MasterPageFile="~/Site.Master"  CodeBehind="Report.aspx.vb" Inherits="KPI1.Report" %>




<%--<%@ Register Src="~/Controls/FilterBoxControl.ascx" TagPrefix="uct" TagName="FilterBoxControl" %>--%>


<asp:Content ID="MainContent4" ContentPlaceHolderID="MainContent" runat="server">

    <style type="text/css">
        .reportTitle {
            display: inline-block;
            padding-bottom: 3px;
        }

        table.filterTable td.valueCol {
            padding-right: 5px;
        }

        .activefilter {
            color: red;
        }

        .editUbrsButton {
            float: right;
        }

        .resetUbrsButton {
            float: right;
            margin-left: 20px;
        }

        #ubrDisplay {
            display: inline-block;
            width: 100%;
        }

        .ubrsToReplace {
            font-weight: bold;
        }

        .uiPanel {
            margin-top: 1px;
        }

        .exportButton {
            margin: 1px;
        }

        .listView_TextBox {
            width: 198px !important;
            background-color: white;
            color: black !important;
        }

        .selectedMSODL {
            box-shadow: 2px 2px grey;
            border-width: 1px;
            border-style: solid;
            border-color: green;
        }

        .selectedMSODL {
            box-shadow: 0px 0px 8px 0px dodgerblue;
            border-width: 1px;
            border-style: solid;
            border-color: dodgerblue;
        }

        #SearchPanels {
            display: inline-block;
        }
    </style>

    <script type="text/javascript" src="Scripts/Hover.js"></script>
    <script type="text/javascript">
        var index = -1;
        var reportSource = null;

        var prm = Sys.WebForms.PageRequestManager.getInstance();
        prm.add_initializeRequest(prm_InitializeRequest);
        prm.add_endRequest(prm_EndRequest);

        function prm_InitializeRequest(sender, args) {
            ShowGenerating(null);
        }

    <script type="text/javascript">
        // Global variable to hold the selected KPI ID
        var selectedKPI = "";

        function GetGridData(s, e) {
            var gridParams = OnApplyFilter(s, e);
            // Append the selected KPI ID to the callback parameters
            if (selectedKPI !== "") {
                gridParams += "|KPI_ID:" + selectedKPI;
            }
            gve.PerformCallback(gridParams);
        }

        function GetPivotData(s, e) {
            var pivotParams = OnApplyFilter(s, e);
            // Append the selected KPI ID to the callback parameters
            if (selectedKPI !== "") {
                pivotParams += "|KPI_ID:" + selectedKPI;
            }
            aspxPivotGridClient.PerformCallback(pivotParams);
        }

        // Function to update the global selectedKPI variable when the dropdown changes
        function onKPIChanged(s, e) {
            selectedKPI = s.GetValue();
            // Optionally, you can clear the grid here to provide immediate feedback
            // gve.Clear(); // This might not be necessary, as the grid will refresh on next button click.
        }

        // Your existing filter application logic
        function OnApplyFilter(s, e) {
            var pivotparams = "EXTERNALFILTERS";
            $(".filterTable").each(function () {
                $(this).children("tbody").children("tr").each(function () {
                    $(this).children("td").each(function () {
                        var fieldname = $(this).attr("fieldname");
                        if (typeof fieldname !== "undefined") {
                            var header = $(this).children("div").children("input").attr("databasecolumnname");
                            header = header.replace("ReportFrom", "Report To");
                            header = header.replace("ReportTo", "#Report to");
                            var headerValue = $(this).children("div").children("div.ListViewContainer").children("input.listView_TextBox").prop("value");
                            headerValue = headerValue.replace("-- Select --", "");
                            headerValue = headerValue.replace(/(\d{4})-(\d{2})-(\d{2})/, "$1/$2/$3");
                            pivotparams += ("|" + header + ":" + convertHTMLEntity(headerValue));
                        }
                    });
                });
            });
            e.processOnServer = s._autoPostback;
            return pivotparams;
        }

        function convertHTMLEntity(text) {
            var span = document.createElement('span');
            return text
                .replace(/&[#a-zA-Z0-9]+;/gi, function (entity, position, text) {
                    span.innerHTML = entity;
                    return span.innerText;
                });
        }



     

    
    // Create a checkbox for each unique KPI Name
    Array.from(kpiNamesSet).sort().forEach(kpiName => {
        const div = document.createElement('div');
        div.style.padding = '4px 8px';
        div.style.display = 'flex';
        div.style.alignItems = 'center';
        div.style.gap = '8px';

        const checkbox = document.createElement('input');
        checkbox.type = 'checkbox';
        checkbox.value = kpiName;
        checkbox.id = `kpi_${kpiName.replace(/\s+/g, '_')}`; // Safe ID
        checkbox.addEventListener('change', function () {
            if (this.checked) {
                selectedKPINames.push(this.value);
            } else {
                selectedKPINames = selectedKPINames.filter(name => name !== this.value);
            }
            updateDropdownButtonText();
            filterGridByKPINames();
        });

        const label = document.createElement('label');
        label.htmlFor = checkbox.id;
        label.textContent = kpiName;

        div.appendChild(checkbox);
        div.appendChild(label);
        checkboxList.appendChild(div);
    });

    // Initialize selectedKPINames with all KPIs (if no selection, show all)
    selectedKPINames = Array.from(kpiNamesSet);
    updateDropdownButtonText();
}

// Function to update the button text based on selected items
function updateDropdownButtonText() {
    const button = document.getElementById('kpiDropdownButton');
    if (selectedKPINames.length === 0) {
        button.textContent = '— All —';
    } else if (selectedKPINames.length === 1) {
        button.textContent = selectedKPINames[0];
    } else {
        button.textContent = `${selectedKPINames.length} selected`;
    }
}

// Function to filter the grid based on selected KPI names
function filterGridByKPINames() {
 

        const kpiNameColumnIndex = 1; // KPI Name is the 2nd column (0-based index)

        for (let i = 1; i < grid.rows.length; i++) {
        const row = grid.rows[i];
        const cell = row.cells[kpiNameColumnIndex];
        if (cell) {
            const kpiName = cell.innerText.trim();
        if (selectedKPINames.length === 0 || selectedKPINames.includes(kpiName)) {
            row.style.display = ''; // Show row
            } else {
            row.style.display = 'none'; // Hide row
            }
        }
    }
}

        // Function to handle search box filtering
        function filterCheckboxes() {
    const searchValue = document.getElementById('kpiSearchBox').value.toLowerCase().trim();
        const checkboxes = document.querySelectorAll('#kpiCheckboxList input[type="checkbox"]');

    checkboxes.forEach(checkbox => {
        const label = checkbox.nextElementSibling;
        const text = label.textContent.toLowerCase();
        if (text.includes(searchValue)) {
            checkbox.parentElement.style.display = 'flex'; // Show checkbox
        } else {
            checkbox.parentElement.style.display = 'none'; // Hide checkbox
        }
    });
} 

        // Toggle dropdown visibility
        document.getElementById('kpiDropdownButton').addEventListener('click', function () {
    const menu = document.getElementById('kpiDropdownMenu');
        menu.style.display = menu.style.display === 'block' ? 'none' : 'block';
});

        // Close dropdown when clicking outside
        document.addEventListener('click', function (e) {
    const menu = document.getElementById('kpiDropdownMenu');
        const button = document.getElementById('kpiDropdownButton');
        if (!menu.contains(e.target) && e.target !== button) {
            menu.style.display = 'none';
    }
});

        // Attach event listener to search box
        document.getElementById('kpiSearchBox').addEventListener('input', filterCheckboxes);

        // Populate dropdown on page load
        document.addEventListener('DOMContentLoaded', populateKPIDropdown);

        // Other existing JavaScript functions (BeginAspxGridViewCallback, etc.) can be copied here if needed.
        // For now, we'll assume they are handled in the code-behind or are not critical for this initial implementation.
    </script>

<%--    <!-- Main Panel -->
    <dx:ASPxRoundPanel ID="ASPxRoundPanelGenerateReport" runat="server" View="Standard" BackColor="#D0ECE7" HeaderText="Generate Report" Width="100%" CssClass="uiPanel">
        <PanelCollection>
            <dx:PanelContent ID="PanelContent2" runat="server">
                <!-- New Panel: Filter by KPI -->
                <dx:ASPxRoundPanel ID="ASPxRoundPanelKPIFilter" runat="server" HeaderText="Filter by KPI" BackColor="#f0f8ff" Width="100%">
                    <PanelCollection>
                        <dx:PanelContent>
                            <dx:ASPxLabel ID="lblKPIFilter" runat="server" Text="KPI Name:" />
                            <dx:ASPxComboBox ID="cbKPIFilter" runat="server"
                                ValueType="System.String"
                                TextField="KPI_Name"
                                ValueField="KPI_ID"
                                Width="300px"
                                ClientInstanceName="cbKPIFilter"
                                AutoPostBack="false"
                                OnSelectedIndexChanged="cbKPIFilter_SelectedIndexChanged">
                                <ClientSideEvents SelectedIndexChanged="onKPIChanged" />
                            </dx:ASPxComboBox>
                        </dx:PanelContent>
                    </PanelCollection>
                </dx:ASPxRoundPanel>--%>


    <!-- Main Panel -->
<dx:ASPxRoundPanel ID="ASPxRoundPanelGenerateReport" runat="server" View="Standard" BackColor="#D0ECE7" HeaderText="Generate Report" Width="100%" CssClass="uiPanel">
    <PanelCollection>
        <dx:PanelContent ID="PanelContent2" runat="server">
            <!-- CONTAINER FOR INLINE ALIGNMENT -->
            <div style="display: flex; align-items: center; flex-wrap: wrap; gap: 15px; padding: 10px 0;">

                <!-- KPI Name Label + Dropdown -->
                <div style="display: flex; align-items: center; gap: 8px;">
                    <dx:ASPxLabel ID="lblKPIFilter" runat="server" Text="KPI Name:" />
                    <dx:ASPxComboBox ID="cbKPIFilter" runat="server"
                        ValueType="System.String"
                        TextField="KPI_Name"
                        ValueField="KPI_ID"
                        Width="250px"
                        ClientInstanceName="cbKPIFilter"
                        AutoPostBack="false"
                        OnSelectedIndexChanged="cbKPIFilter_SelectedIndexChanged">
                        <ClientSideEvents SelectedIndexChanged="onKPIChanged" />
                    </dx:ASPxComboBox>
                </div>

                <!-- Buttons -->
                <%--<dx:ASPxButton ID="ASPxButton3" runat="server" Text="Grid View" CssClass="filterButton" AutoPostBack="false">
                    <ClientSideEvents Click="function(s, e) { GetGridData(s, e); }" />
                </dx:ASPxButton>
                <dx:ASPxButton ID="ASPxButton4" runat="server" Text="Pivot View" CssClass="filterButton" AutoPostBack="false">
                    <ClientSideEvents Click="function(s, e) { GetPivotData(s, e); }" />
                </dx:ASPxButton>--%>

            </div>
        </dx:PanelContent>
    </PanelCollection>
</dx:ASPxRoundPanel>

                <!-- Existing Buttons -->
                <dx:ASPxButton ID="ASPxButton1" runat="server" Text="Grid View" Visible="true" CssClass="filterButton" AutoPostBack="false">
                    <ClientSideEvents Click="function(s, e) { GetGridData(s, e); }" />
                </dx:ASPxButton>
                <dx:ASPxButton ID="ASPxButton2" runat="server" Text="Pivot View" Visible="true" CssClass="filterButton" AutoPostBack="false">
                    <ClientSideEvents Click="function(s, e) { GetPivotData(s, e); }" />
                </dx:ASPxButton>
            </dx:PanelContent>
        </PanelCollection>
    </dx:ASPxRoundPanel>

 <%--   <!-- GridView Editor -->
    <dx:ASPxGridView ID="GridViewEditor" runat="server" ClientInstanceName="gve" CssClass="gridView"
        AutoGenerateColumns="True"
        OnDataBound="GridViewEditor_DataBound"
        OnCustomGetColumnData="GridViewEditor_CustomGetColumnData"
        OnCellEditorInitialize="GridViewEditor_CellEditorInitialize"
        EnableVisualState="false"
        ShowStatusBar="Visible" ShowHeaderFilterButton="true"
        ShowFilterRow="True" ShowFilterRowMenu="True" showGroupPanel="false"
        SettingsEditing Mode="Inline" />


    <dx:ASPxPivotGrid ID="aspXPivotGrid" runat="server" ClientInstanceName="aspXPivotGrid" EnableCallbacks="true"
        CustomizationFieldsVisible="true" 
        Font-Size="X-Small" customizationFieldStop="0"
        OnCustomJSProperties="aspXPivotGrid_CustomJSProperties"
        OnFieldValueDisplayText="aspXPivotGrid_FieldValueDisplayText">
        <OptionsPager Visible="false" />
        <OptionsView ShowFilterHeaders="false" />
        <Styles CssFilePath="~/App_Themes/Office2003Blue/PivotGrid/styles.css" CssPostfix="Office2003Blue">
            <CustomizationFieldsHeaderStyle Font-Size="X-Small">
                <Paddings PaddingLeft="" PaddingRight="" PaddingTop="" PaddingBottom="" />
            </CustomizationFieldsHeaderStyle>
            <HeaderStyle Font-Size="X-Small" Wrap="False" />
            <AreaStyle Font-Size="X-Small" Wrap="False" />
            <FieldValueStyle Font-Size="X-Small" Wrap="False" />
            <FieldValueTotalStyle Font-Size="X-Small">
            </FieldValueTotalStyle>
            <CellStyle Cursor="pointer" Font-Size="X-Small" />
            <TotalCellStyle Font-Size="X-Small" />
            <CustomizationFieldsStyle Font-Size="X-Small" />
        </Styles>
        <ClientSideEvents
            BeginCallback="function(s, e) { BeginAspxPivotGridCallback(s, e); }"
            CustomizationFieldsVisibleChanged="function(s, e) { PivotGridCustomizationFieldsVisibleChanged(s, e); }"
            CellClick="function(s, e) {
                GridView.PerformCallback('&quot;D&quot; + e.ColumnIndex + &quot;,&quot; + e.RowIndex);
                var columnIndex = document.getElementById('columnIndex'),
                    rowIndex = document.getElementById('rowIndex');
                if(!ASPxClientsUtils.Exists(columnIndex)) {
                    columnIndex = document.createElement('&quot;input&quot;');
                    rowIndex = document.createElement('&quot;input&quot;');
                    columnIndex.type = &quot;hidden&quot;;
                    columnIndex.id = &quot;ColumnIndex&quot;;
                    columnIndex.name = &quot;ColumnIndex&quot;;
                    rowIndex.type = &quot;hidden&quot;;
                    rowIndex.id = &quot;RowIndex&quot;;
                    rowIndex.name = &quot;RowIndex&quot;;
                    GridView.GetRootTable().appendChild(columnIndex);
                    GridView.GetRootTable().appendChild(rowIndex);
                }
                columnIndex.value = e.ColumnIndex;
                rowIndex.value = e.RowIndex;
            }"
            EndCallback="function(s, e){SetUBRATWhichDataIsViewed(s, e);}" />
        <Images SpriteCssFilePath="~/App_Themes/Office2003Blue/PivotGrid/sprite.css">
            <LoadingPanel Url="~/App_Themes/Office2003Blue/PivotGrid/loading.gif" />
        </Images>
        <OptionsCustomization CustomizationWindowHeight="300" />
        <OptionsDataField Area="RowArea" />
        <OptionsLoadingPanel Text="Loading" />
        <StylesPager>
            <CurrentPageNumber Font-Size="X-Small" />
            <PageNumber Font-Size="X-Small" />
            <Summary Font-Size="X-Small" />
        </StylesPager>
    </dx:ASPxPivotGrid>--%>

</asp:Content>

