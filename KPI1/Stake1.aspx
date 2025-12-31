<%@ Page Language="vb" AutoEventWireup="false"    MasterPageFile="~/Site.Master"  CodeBehind="Stake1.aspx.vb" Inherits="KPI1.Stake1" %>





<%@ Register Assembly="DevExpress.Web.v25.1, Version=25.1.6.0, Culture=neutral"
    Namespace="DevExpress.Web" TagPrefix="dx" %>

<%@ Register Assembly="DevExpress.Web.ASPxPivotGrid.v25.1"
    Namespace="DevExpress.Web.ASPxPivotGrid"
    TagPrefix="dxpg" %>

<%--<%@ Register Assembly="DevExpress.XtraPivotGrid.v25.1, Version=25.1.4.0, Culture=neutral"
    Namespace="DevExpress.XtraPivotGrid" TagPrefix="xpg" %>--%>

<%@ Register Assembly="DevExpress.XtraPivotGrid.v25.1, Version=25.1.6.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a"
    Namespace="DevExpress.XtraPivotGrid" TagPrefix="xpg" %>


<%@ Register Assembly="DevExpress.Web.ASPxPivotGrid.v25.1, Version=25.1.6.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a"
    Namespace="DevExpress.Web.ASPxPivotGrid"
    TagPrefix="dxpg" %>


<asp:Content ID="Content10" ContentPlaceHolderID="MainContent" Runat="Server">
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

     /* Make input fields and arrow icons show pointer cursor */
    .custom-dropdown input[type="text"],
    .custom-dropdown .custom-arrow {
        cursor: pointer;
    }

    /* Optional: Add hover effect for better UX */
    .custom-dropdown input[type="text"]:hover {
        border-color: #888;
    }

    
    .filter-grid {
        display: grid;
        grid-template-columns: 150px 1fr;
        gap: 10px 12px;
        align-items: center;
        margin-bottom: 12px;
    }

    .combo-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 16px 24px;
        margin-top: 16px;
    }

    .combo-item {
        display: grid;
        grid-template-columns: 150px 1fr;
        align-items: center;
        gap: 10px;
    }


    /* Position Field List on right */
.dxpgvFieldList {
    position: fixed !important;
    right: 0 !important;
    top: 100px !important;
    width: 250px !important;
    height: auto !important;
    z-index: 1000 !important;
}

       .report { width: 100%; margin: 10px; padding: 10px; border: 1px solid #ccc; font-family: Arial; }
        .header { font-weight: bold; background-color: #f0f0f0; padding: 5px; }
        .grid { border-collapse: collapse; width: 100%; }
        .export-button { background: #007bff; color: white; padding: 5px 10px; margin: 5px; border: none; cursor: pointer; }
        .filter-panel { float: left; margin: 10px; }


        </style>
<table>
    <tr>
        <td height="30" valign="top">
            <asp:label ID="Reporttitle" runat="server" CssClass="Header_FromTreelist2003" Text="Stakeholder Report"></asp:label>
        </td>
    </tr>
</table>


    <script type="text/javascript">



       
        function exportReport(type) {
            if (validateForm()) {
                window.location = 'KPIReport.aspx?export=' + type;
            }
        }


        let selectedKPINames = new Set();
        var selectedKPI = "";
        function onKPIChanged(s, e) {
            selectedKPI = s.GetValue(); // This is the KPI_ID
        }





        // Global variables to hold selected values
        let selectedKPIID = "";
        let selectedKPIName = "";



        ///--------------started -----------------//

        function initDropdowns() {
            const grid = document.getElementById('<%= gvKPI.ClientID %>');
            if (!grid || grid.rows.length <= 1) return;

            // Collect unique values for e

            for (let i = 1; i < grid.rows.length; i++) {
                const row = grid.rows[i];
            }

            function populateDropdown(dropdownId, values, selectedSet) {
                const checkboxList = document.getElementById(`${dropdownId}CheckboxList`);
                checkboxList.innerHTML = '';
                values.forEach(value => {
                    const div = document.createElement('div');
                    div.style.padding = '4px 8px';
                    div.style.display = 'flex';
                    div.style.alignItems = 'center';
                    div.style.gap = '8px';

                    const checkbox = document.createElement('input');
                    checkbox.type = 'checkbox';
                    checkbox.value = value;
                    checkbox.id = `${dropdownId}_${value.replace(/\s+/g, '_')}`; // Safe ID
                    checkbox.addEventListener('change', function () {
                        if (this.checked) {
                            selectedSet.add(this.value);
                        } else {
                            selectedSet.delete(this.value);
                        }
                        applyFilters();
                    });

                    const label = document.createElement('label');
                    label.htmlFor = checkbox.id;
                    label.textContent = value;
                    div.appendChild(checkbox);
                    div.appendChild(label);
                    checkboxList.appendChild(div);
                });
            }

            function applyFilters() {
                const grid = document.getElementById('<%= gvKPI.ClientID %>');
            if (!grid) return;

            for (let i = 1; i < grid.rows.length; i++) {
                const row = grid.rows[i];

                row.style.display = show ? '' : 'none';
            }
        }

        // Function to handle search box filtering
        function filterCheckboxes(dropdownId) {
            const searchValue = document.getElementById(`${dropdownId}SearchBox`).value.toLowerCase().trim();
            const checkboxes = document.querySelectorAll(`#${dropdownId}CheckboxList input[type="checkbox"]`);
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
        ['KPIID', 'KPINAME'].forEach(type => {
            document.getElementById(`${type}SearchBox`).addEventListener('focus', function () {
                const menu = document.getElementById(`${type}CheckboxList`);
                menu.style.display = 'block';
            });

            // Close dropdown when clicking outside
            document.addEventListener('click', function (e) {
                const menu = document.getElementById(`${type}CheckboxList`);
                const searchBox = document.getElementById(`${type}SearchBox`);
                if (!menu.contains(e.target) && e.target !== searchBox) {
                    menu.style.display = 'none';
                }
            });

            // Attach event listener to search box
            document.getElementById(`${type}SearchBox`).addEventListener('input', function () {
                filterCheckboxes(type);
            });
        });

        // Initialize after page load
        window.addEventListener('load', initDropdowns);
        // Re-initialize after callbacks
        cpMain.EndCallback.AddHandler(function (s, e) { initDropdowns(); });

        ///---------------xx---------------------//

        function applyKPIFilter() {
            const grid = document.getElementById('<%= gvKPI.ClientID %>');
            if (!grid) return;
            const nameColIndex = 2;

            for (let i = 1; i < grid.rows.length; i++) {
                const row = grid.rows[i];
                const name = row.cells[nameColIndex]?.innerText.trim() || '';
                row.style.display = (selectedKPINames.size === 0 || selectedKPINames.has(name)) ? '' : 'none';
            }
        }

        // Toggle dropdown
        document.getElementById('kpiSearchBox').onfocus = function () {
            initKPIDropdown();
            document.getElementById('kpiDropdownMenu').style.display = 'block';
        };

        // Close dropdown on outside click
        document.addEventListener('click', function (e) {
            if (!e.target.closest('#kpiDropdownMenu') && e.target.id !== 'kpiSearchBox') {
                document.getElementById('kpiDropdownMenu').style.display = 'none';
            }
        });

        // Initialize on load
        window.addEventListener('load', function () {
            cpMain.EndCallback.AddHandler(initKPIDropdown);
            initKPIDropdown();
        });

        /// -----XX---------//

        function populateDropdown(dropdownId, values, selectedValue) {
            const select = document.getElementById(dropdownId);
            select.innerHTML = '<option value="">— All —</option>';
            values.forEach(val => {
                if (!val) return;
                const opt = document.createElement('option');
                opt.value = val;
                opt.textContent = val;
                if (val === selectedValue) opt.selected = true;
                select.appendChild(opt);
            });
        }

        function filterGridByKPIID() {
            selectedKPIID = document.getElementById('kpiIdDropdown').value;
            applyFilters();
        }

        function filterGridByKPIName() {
            selectedKPIName = document.getElementById('kpiNameDropdown').value;
            applyFilters();
        }

        function applyFilters() {
            const grid = document.getElementById('<%= gvKPI.ClientID %>');
                if (!grid) return;

                const kpiIdColIndex = 1;
                const kpiNameColIndex = 2;

                for (let i = 1; i < grid.rows.length; i++) {
                    const row = grid.rows[i];
                    const idCell = row.cells[kpiIdColIndex]?.innerText.trim() || '';
                    const nameCell = row.cells[kpiNameColIndex]?.innerText.trim() || '';

                    const show = (selectedKPIID === '' || idCell === selectedKPIID) &&
                        (selectedKPIName === '' || nameCell === selectedKPIName);

                    row.style.display = show ? '' : 'none';
                }
            }

            // Initialize after page load
            window.addEventListener('load', initDropdowns);
            // Re-initialize after callbacks (optional)
            // cpMain.EndCallback.AddHandler(function(s, e) { initDropdowns(); });

            // Global variable to hold the selected KPI ID (from KPI Name dropdown)
            var selectedKPI = "";

            // When KPI Name dropdown changes, store its Value (which is KPI_ID)
            function onKPINameChanged(s, e) {
                selectedKPI = s.GetValue(); // This is the KPI_ID
            }

            // When KPI ID dropdown changes, also update selectedKPI
            function onKPIIDChanged(s, e) {
                selectedKPI = s.GetValue(); // This is also KPI_ID
            }

            document.addEventListener("DOMContentLoaded", function () {
                const dropdowns = [
                    { inputId: "KPIID", listId: "KPIID" },
                    { inputId: "KPINAME", listId: "KPINAME" }

                ];

                dropdowns.forEach(({ inputId, listId }) => {
                    const input = document.getElementById(inputId);
                    const list = document.getElementById(listId);

                    input.addEventListener("click", () => {
                        list.style.display = list.style.display === "none" ? "block" : "none";
                    });

                    document.addEventListener("click", (e) => {
                        if (!input.contains(e.target) && !list.contains(e.target)) {
                            list.style.display = "none";
                        }
                    });
                });
            });



            function setupSearchFilter(inputId, listId) {
                const input = document.getElementById(inputId);
                const list = document.getElementById(listId);

                input.addEventListener("input", function () {
                    const filter = input.value.toLowerCase();
                    const items = list.querySelectorAll("label");

                    items.forEach(item => {
                        const text = item.textContent.toLowerCase();
                        item.style.display = text.includes(filter) ? "block" : "none";
                    });
                });
            }

            document.addEventListener("DOMContentLoaded", function () {
                setupSearchFilter("KPI Name", "KPI Name");

            });



            function setupSearchableDropdown(dropdownId, values) {
                const searchBox = document.getElementById(`${dropdownId}SearchBox`);
                const checkboxList = document.getElementById(`${dropdownId}CheckboxList`);

                // Populate checkboxes
                checkboxList.innerHTML = '';
                values.forEach(val => {
                    const div = document.createElement('div');
                    div.style.padding = '4px 8px';
                    div.style.display = 'flex';
                    div.style.alignItems = 'center';
                    div.style.gap = '8px';

                    const checkbox = document.createElement('input');
                    checkbox.type = 'checkbox';
                    checkbox.value = val;

                    const label = document.createElement('label');
                    label.textContent = val;

                    div.appendChild(checkbox);
                    div.appendChild(label);
                    checkboxList.appendChild(div);
                });

                // Show dropdown on focus
                searchBox.addEventListener('focus', () => {
                    checkboxList.style.display = 'block';
                });

                // Hide dropdown on outside click
                document.addEventListener('click', (e) => {
                    if (!searchBox.contains(e.target) && !checkboxList.contains(e.target)) {
                        checkboxList.style.display = 'none';
                    }
                });

                // Filter checkboxes
                searchBox.addEventListener('input', () => {
                    const filter = searchBox.value.toLowerCase();
                    const items = checkboxList.querySelectorAll('label');
                    items.forEach(label => {
                        const match = label.textContent.toLowerCase().includes(filter);
                        label.parentElement.style.display = match ? 'flex' : 'none';
                    });
                });
            }


    </script>



    <dx:ASPxCallbackPanel ID="cpMain" runat="server" ClientInstanceName="cpMain" OnCallback="cpMain_Callback">
        <PanelCollection>
            <dx:PanelContent>


                                <!-- ===== Generate Report Panel ===== -->
                <dx:ASPxRoundPanel ID="ASPxRoundPanelGenerateReport" runat="server" View="Standard" BackColor="#D0ECE7" HeaderText="Generate Report" Width="100%" CssClass="uiPanel">
                    <PanelCollection>
                        <dx:PanelContent ID="PanelContent2" runat="server">
                           
                            <div style="display: flex; align-items: center; gap: 8px; padding: 8px;">
                                <!-- Inside the dx:PanelContent of ASPxRoundPanelGenerateReport -->

                                   <!-- Custom Arrow -->
                                    <div style="position: absolute; right: 8px; top: 50%; transform: translateY(-50%); pointer-events: none;">
                                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#333" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                            <polyline points="6 9 12 15 18 9"></polyline>
                                        </svg>
                                    </div>
                                </div>
                            <!-- KPI Name Multi-Select with Search -->
            


<div class="combo-grid">
    <!-- KPI Name -->
    <div class="combo-item">
        <dx:ASPxLabel ID="lblKPIName" runat="server" Text="KPI Name:" />
        <dx:ASPxComboBox ID="cbKPIName" runat="server"
            Width="250px"
            ValueType="System.String"
            TextField="KPI_Name"
            ValueField="KPI_Name"
            DropDownStyle="DropDown"
            IncrementalFilteringMode="Contains"
            ClientInstanceName="cbKPIName"
            AutoPostBack="false">
            <ClientSideEvents SelectedIndexChanged="function(s,e){ applyRegionFilter(); }" />
        </dx:ASPxComboBox>
    </div>




    <div class="combo-grid">
      <div class="combo-item">
        <dx:ASPxLabel ID="lblKPIID" runat="server" Text="KPI ID:" />
       <dx:ASPxComboBox ID="cbKPIID" runat="server" 
        Width="300px"
    TextField="Name" 
        ValueField="ID"
    CallbackPageSize="50"
    DropDownStyle="DropDown"
    FilterMinLength="1"
    IncrementalFilteringMode="Contains"
    EnableSelectAll="true"
    EnableMultiSelect="true"
    ValueType="System.String"
    MultiSelectMode="CheckBox"
    ClientInstanceName="cbKPIID"
      AutoPostBack="false" >
    <ClientSideEvents SelectedIndexChanged="function(s,e){ applyRegionFilter(); }" />
            
</dx:ASPxComboBox>
          </div>
                            <!-- Buttons -->
                            <div style="margin-top: 10px; display: flex; gap: 8px; flex-wrap: wrap;">
                                <div style="margin-top: 10px; display: flex; flex-direction: row; gap: 8px; align-items: center; flex-wrap: nowrap;">
                                <dx:ASPxButton ID="ASPxButton1" runat="server" Text="Apply Filter" AutoPostBack="false">
                                    <ClientSideEvents Click="function(){ cpMain.PerformCallback('apply'); }" />
                                </dx:ASPxButton>
                                <dx:ASPxButton ID="ASPxButton2" runat="server" Text="Export Grid (XLSX)" AutoPostBack="false">
                                    <ClientSideEvents Click="function(){ cpMain.PerformCallback('exportGrid'); }" />
                                </dx:ASPxButton>
                                <dx:ASPxButton ID="ASPxButton3" runat="server" Text="Export Pivot (XLSX)" AutoPostBack="false">
                                    <ClientSideEvents Click="function(){ cpMain.PerformCallback('exportPivot'); }" />
                                </dx:ASPxButton>
                            </div>
                        </dx:PanelContent>
                    </PanelCollection>
                </dx:ASPxRoundPanel>
               
                <br />
                
                <div class="section">
                    <%--<dx:ASPxGridView ID="gvKPI" runat="server" ClientInstanceName="gvKPI"
                        KeyFieldName="ID" Width="100%" OnHtmlDataCellPrepared="gvKPI_HtmlDataCellPrepared">
                        <Settings ShowFilterRow="True" ShowGroupPanel="True" />
                        <SettingsBehavior AllowSort="True" AllowGroup="True" />
                        <SettingsPager PageSize="15" />
                    </dx:ASPxGridView>
                    <dx:ASPxGridViewExporter ID="gridExporter" runat="server" GridViewID="gvKPI" />
                </div>--%>



                    <div class="filter-panel">
                <asp:Label ID="lblSearch" runat="server" Text="Search KPI Name:"></asp:Label>
                <asp:TextBox ID="txtSearch" runat="server"></asp:TextBox>
                <asp:Button ID="btnSearch" runat="server" Text="Search" OnClick="btnSearch_Click" OnClientClick="return validateForm();" />
            </div>



                    <dx:ASPxGridView ID="gvKPI" runat="server" AutoGenerateColumns="False" Width="100%" 
                KeyFieldName="KPI_ID" OnDataBinding="gvKPI_DataBinding">
                <Columns>
                    <dx:GridViewDataTextColumn FieldName="KPI_ID" Caption="KPI ID" VisibleIndex="0" Width="20%">
                        <HeaderStyle CssClass="header" />
                    </dx:GridViewDataTextColumn>
                    <dx:GridViewDataTextColumn FieldName="KPI_Name" Caption="KPI Name" VisibleIndex="1" Width="80%">
                        <HeaderStyle CssClass="header" />
                    </dx:GridViewDataTextColumn>
                </Columns>
                <SettingsPager PageSize="10" />
                <SettingsBehavior AllowSort="true" AllowPaging="true" />
            </dx:ASPxGridView>
            
            <!-- Export Buttons -->
            <div style="margin: 10px;">
                <input type="button" class="export-button" value="Export PDF" onclick="exportReport('pdf');" />
                <input type="button" class="export-button" value="Export Excel" onclick="exportReport('excel');" />
                <input type="button" class="export-button" value="Export Word" onclick="exportReport('word');" />
            </div>
            
            <!-- Crystal Reports Viewer for Preview (Optional) -->
            <CR:CrystalReportViewer ID="crvKPI" runat="server" Visible="false" />
            
            <asp:Label ID="lblError" runat="server" ForeColor="Red" Visible="false"></asp:Label>
        </div>





                <div class="section">
                    <dxpg:ASPxPivotGrid ID="pvKPI" runat="server" ClientInstanceName="pvKPI"
                        OnCellClick="pvKPI_CellClick">
   <%--                     <Fields>
                            <dxpg:PivotGridField ID="fieldKPISection" FieldName="KPI Section" Area="RowArea" Caption="KPI Section" />
                            <dxpg:PivotGridField ID="fieldKPIName" FieldName="KPI ID" Area="RowArea" Caption="KPI ID" />
                            <dxpg:PivotGridField ID="fieldActive" FieldName="Active" Area="ColumnArea" Caption="Active" />
                            <dxpg:PivotGridField ID="fieldCount" FieldName="KPI_ID" Area="DataArea" Caption="Count of KPI" SummaryType="Count" />
                             <dxpg:PivotGridField ID="fieldKPIID" FieldName="KPI ID" Area="RowArea" Caption="KPI ID" />
                            <dxpg:PivotGridField ID="fieldY" FieldName="IsY" Area="DataArea" Caption="Y" SummaryType="Sum" />
                                <dxpg:PivotGridField ID="fieldN" FieldName="IsN" Area="DataArea" Caption="N" SummaryType="Sum" />
                                <dxpg:PivotGridField ID="fieldGrandTotal" FieldName="KPI ID" Area="DataArea" Caption="Grand Total" SummaryType="Count" />

                            
                        </Fields>--%>

<%--                        <Fields>
                            <dxpg:PivotGridField ID="fieldKPISection" FieldName="KPI_Section" Area="RowArea" Caption="KPI Section" />
                            <dxpg:PivotGridField ID="fieldKPIID" FieldName="KPI ID" Area="RowArea" Caption="KPI ID" />


                            <dxpg:PivotGridField ID="fieldY" FieldName="IsY" Area="DataArea" Caption="Y" SummaryType="Sum" />


                         <dxpg:PivotGridField ID="fieldN" FieldName="IsN" Area="DataArea" Caption="N" SummaryType="Sum" />

                            <dxpg:PivotGridField ID="fieldGrandTotal" FieldName="KPI ID" Area="DataArea" Caption="Grand Total" SummaryType="Count" />
                        </Fields>--%>

                            <OptionsCustomization AllowDrag="True" AllowFilter="True" AllowSort="True" />
                            <OptionsView ShowColumnGrandTotals="True" ShowRowGrandTotals="True" />

  
                            <Fields>
                             <dxpg:PivotGridField ID="fieldKPISection" FieldName="KPI_Section" Area="RowArea" Caption="KPI Section" />
                                <dxpg:PivotGridField ID="fieldKPIID" FieldName="KPI ID" Area="RowArea" Caption="KPI ID" />
        

                             <dxpg:PivotGridField ID="fieldY" FieldName="IsY" Area="DataArea" Caption="Y" SummaryType="Sum" />
                                <dxpg:PivotGridField ID="fieldN" FieldName="IsN" Area="DataArea" Caption="N" SummaryType="Sum" />
                                <dxpg:PivotGridField ID="fieldGrandTotal" FieldName="KPI ID" Area="DataArea" Caption="Grand Total" SummaryType="Count" />
                         </Fields>

                            <ClientSideEvents Init="function(s, e) { s.ShowFieldList(); }" />
                        

                       <%-- <OptionsView ShowGrandTotals="True" ShowColumnGrandTotals="True" />--%>
                        <OptionsCustomization AllowFilter="True" AllowSort="True" />
                        <OptionsView ShowColumnGrandTotals="True" />
                    </dxpg:ASPxPivotGrid>

                    <dxpg:ASPxPivotGridExporter ID="pivotexporter" runat="server" ASPxPivotGridID="pvKPI" />
                </div>

                <div class="section">
                    <dx:ASPxGridView ID="gvGroupMembers" runat="server" AutoGenerateColumns="False"
                        Width="320px" Theme="Office2003Blue">
                        <Columns>
                            <dx:GridViewDataTextColumn FieldName="KPI_ID" Caption="KPI ID" VisibleIndex="0" />
                            <dx:GridViewCommandColumn ShowDeleteButton="True" Caption="Remove" VisibleIndex="1" />
                        </Columns>
                        <SettingsPager PageSize="10" />
                    </dx:ASPxGridView>

                    <dx:ASPxPopupControl ID="popupDrillDown" runat="server" ClientInstanceName="popupDrillDown"
                        Modal="True" HeaderText="Drilldown Details" Width="1000px">
                        <ContentCollection>
                            <dx:PopupControlContentControl>
                                <dx:ASPxGridView ID="gvDrill" runat="server" KeyFieldName="ID" Width="100%">
                                    <SettingsPager PageSize="15" />
                                </dx:ASPxGridView>
                                <div style="margin-top:10px; text-align:right;">
                                    <dx:ASPxButton ID="btnClosePopup" runat="server" Text="Close" AutoPostBack="false">
                                        <ClientSideEvents Click="function(){ popupDrillDown.Hide(); }" />
                                    </dx:ASPxButton>
                                </div>
                            </dx:PopupControlContentControl>
                        </ContentCollection>
                    </dx:ASPxPopupControl>
                </div>

            </dx:PanelContent>
        </PanelCollection>
    </dx:ASPxCallbackPanel>

</asp:Content>