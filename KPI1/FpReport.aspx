<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="FpReport.aspx.vb" Inherits="KPI1.FpReport" %>

<%@ Register Src="~/Controls/FilterBoxControl.ascx" TagPrefix="uc1" TagName="FilterBoxControl" %>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" Runat="Server">
    <link href="App_Themes/MaintainData.css" rel="stylesheet" />
    <style type="text/css">
        .reportTitle {
            display: inline-block;
            padding-bottom: 3px;
        }

        table.filterTable td.valueCol {
            padding-right: 5px;
        }

        .activeFilter {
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

.Listview_TextBox {
    width: 198px !important;
    background-color: white;
    color: black !important;
}

.selectedMSDDL {
    box-shadow: 2px 2px grey;
    border-width: 1px;
    border-style: solid;
    border-color: green;
}

.selectedMSDDL {
    box-shadow: 0px 0px 8px 0px dodgerblue;
    border-width: 1px;
    border-style: solid;
    border-color: dodgerblue;
}

#SearchPanels {
    display: inline-block;
}
<script type="text/javascript" src="scripts/Hover.js"></script>
<script type="text/javascript">
var index = '-1';

var reportSource = null;

var prm = Sys.WebForms.PageRequestManager.getInstance();
prm.add_initializeRequest(prm_InitializeRequest);
prm.add_endRequest(prm_EndRequest);

function prm_InitializeRequest(sender, args) {
    ShowGenerating(true);
}

function prm_EndRequest(sender, args) {
    var scheduled = document.getElementById('<%= hdnScheduleOnExport.ClientID %>').value;
    var overSized = $("#<%= hdnOversizedReport.ClientID %>").val();
    var exportReportType = document.getElementById('<%= hdnExportReportType.ClientID %>').value;

    HideGenerating();
    if (overSized == 'true') {
        OverSizedReportWarningPopup.Show();
    }
    else {
        if (scheduled == 'true') {
            if (reportSource == 'drilldowngrid') {
                btnXLExport.SetClientVisible(false);
            }
            ShowReportScheduled();
        }
		else {
    if (reportSource == 'drilldowngrid') {
        btnXlsExport.SetClientVisible(false);
        btnPopupAutoExportGridView.DoClick();
    } else {
        btnAutoExportGridView.DoClick();
    }
}

function grid_RowClick(s, e) {
    if (grid.IsEditing() == true) {
        index = e.visibleIndex;
        s.UpdateEdit();
    } else {
        s.SetFocusedRowIndex(e.visibleIndex); // for better visual appearance
        s.StartEditRow(e.visibleIndex);
    }
}

function OnAddNewRow(s, e) {
    gve.AddNewRow();
}

function GetGridData(s, e) {
    var gridParams = OnApplyFilter(s, e);
    gve.PerformCallback(gridParams);
}

function GetPivotData(s, e) {
    var pivotParams = OnApplyFilter(s, e);
    aspxPivotGridClient.PerformCallback(pivotParams);
}
 function OnApplyFilter(s, e) {
    var pivotparams = "EXTRAFILTERS";
    $(".filterTable").each(function () {
        $(this).children('tbody').children('tr').each(function () {
            $(this).children('td').each(function () {
                var fieldname = $(this).attr("fieldname");
                if (typeof fieldname != "undefined") {
                    var header = $(this).children('div').children('input').attr("databasecolumnname");
                    header = header.replace("ReportFrom", "Report From");
                    header = header.replace("ReportTo", "Report To");
                    var headerValue = $(this).children('div.ListViewContainer').children('input.ListView_TextBox').prop("value");
                    headerValue = headerValue.replace("-- Select --", "");
                    headerValue = headerValue.replace(/\|/g, "C");
                    pivotparams = (pivotparams + "|" + header + ":" + convertHTMLEntity(headerValue));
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
        .replace(/&[A-Za-z0-9]+;/gi, function (entity, position, text) {
            span.innerHTML = entity;
            return span.innerText;
        });
}
function OnExpandCollapseButtonClick(s, e) {
    var isVisible = ContentPanel.GetClientVisible();
    s.SetText(isVisible ? "+" : "-");
    ContentPanel.SetClientVisible(!isVisible);
}

function gve_OnCustomButtonClick(s, e) {
    // Get the filter values
    s.PerformCallback("edit|" + e.visibleIndex);
}

function gve_EndCallback(s, e) {
    LoadingPanel.Hide();
}

function encodePipes(str) {
    return String(str).replace(/\|/g, '%7C');
}

function ShowLoading() {
    document.getElementById("spinner").style.display = "block";
}

function HideLoading() {
    document.getElementById("spinner").style.display = 
}

function ShowGenerating(reportSource) {
    if (reportSource != null) {
        //$('#hdnExportReportType').val(reportSource);
        reportSource = reportSource;

        // document.getElementById('<%= hdnExportReportType.ClientID %>').value = report;
      document.getElementById("reportSpinner").style.display = "block";
}

function HideGenerating() {
    document.getElementById("reportSpinner").style.display = "none";
}

function ShowReportScheduled() {
    var scheduledMessage = document.getElementById('<%= hdnReportScheduledMessage.ClientID %>').value;
    alert(scheduledMessage + '\n\nAn email will be sent to you confirming its availability with a link to download');
    //alert('This extract has been scheduled for 22:00 hr GMT. \n\nAn email will be sent to you confirming its availability with a link to download');
}

function ShowDrillDown() {
    var mainTable = aspxPivotGridClient.GetMainTable();
    DrillDownWindow.ShowAtPos(ASPxClientUtils.GetAbsoluteX(mainTable), ASPxClientUtils.GetAbsoluteY(mainTable));
}

function BeginAspxGridViewCallback(s, e) {
    var isVisible = aspxPivotGridClient.GetVisible();
    if (isVisible) {
        aspxPivotGridClient.SetVisible(false);
        btnAspxPivotGridExport.SetClientVisible(false);
    }

    gve.SetVisible(true);
	btnXlsExport.SetClientVisible(true);
}
  function BeginAspxGridViewCallback(s,e)
  {
  var isVisible = gve.GetVisible();
  if(isVisible){
  gve.SetVisible(false);
  btnXLExport.SetClientVisible(false);
  }
  aspxPivotGridClient.SetVisible(true);
  btnAspxPivotGridExport.SetClientVisible(true);
  }
  function PivotGridCustomizationFieldsVisibleChanged(s, e) {
    updateSortText(aspxPivotGridClient.cpSortOrder);
    updateFilterText(aspxPivotGridClient.cpFilterOrder);
}

$(document).ready(function () {
    aspxPivotGridClient.SetClientVisible(false);
    btnAspxPivotGridExport.SetClientVisible(false);

    var isGridViewShown = document.getElementById('<%= hdnShowGridView.ClientID %>').value;
    if (isGridViewShown != "true") {
        gve.SetClientVisible(false);
        btnXlsExport.SetClientVisible(false);
    }

    $("input").change(function () {
        var isDateField = $(this).closest("table");
        if (isDateField.attr("class") == "DateField") {
            var msddlType = isDateField.parent("div").parent("div").siblings("div").children("input");
            if (msddlType.attr("databasecolumnname") == "Report From") {
                var dateFromValue = $(this).attr("value");
                var dateToObject = $("input[databasecolumnname='Report To']").parent("div").siblings("div.ListViewBox").children("div").eq(1).children("table").children("tbody").children("tr");
                dateToObject.each(function () {
                    var itemTr = $(this);
                    var itemTrValue = itemTr.find("input").attr("value");
                    var x = dateFromValue.split("-");
                    x = [x[2] + "-" + x[1] + "-" + x[0]];
                    var y = itemTrValue.split("-");
                    y = [y[2] + "-" + y[1] + "-" + y[0]];
                    var dateFrom = new Date(x);
                    var dateTo = new Date(y);
                    if ((dateTo - dateFrom) >= 0) {
                        itemTr.attr("style", "display:block");
						itemTr.find("input").attr("disabled",false);
						var dateTo = new Date(y);
if ((dateTo - dateFrom) >= 0) {
    itemTr.attr("style", "display:block");
    itemTr.find("input").attr("disabled", false);
} else {
    itemTr.attr("style", "display:none");
    itemTr.find("input").prop("checked", false);
}
}).promise().done(function () {
    var itemTrValueSec = $("input[databasecolumnname='Report To']").attr("value");
    var x = dateFromValue.split("-");
    x = x[2] + "-" + x[1] + "-" + x[0];
    var y = itemTrValueSec.split("-");
    y = y[2] + "-" + y[1] + "-" + y[0];
    var dateFromSec = new Date(x);
    var dateToSec = new Date(y);
    if ((dateToSec - dateFromSec) <= 0) {
        $("input[databasecolumnname='Report To']").attr("value", dateFromValue);
        dateToObject.find("input").prop("checked", false);
        dateToObject.each(function () {
            if ($(this).find("input").attr("value") == dateFromValue) {
                $(this).find("input").prop("checked", true);
			}
				});
			}
			});
		} else {
			return false;
	}
		} else {
		return false;
		}
			});
						
						
function updateSortText(str) {
}		

function updateFilterText(str) {
}

function ResetSetUBRAtWhichDataIsViewed(s, e) {
    $('#<%=UBRs.ClientID%>').html(s.cpCurrentUbrs);
    $('.resetUbrsButton').hide();
    if (s.cpCurrentUbrs == "All") {
        $('.lblAllDescription').show();
    }
    else {
        $('.lblAllDescription').hide();
    }
}

function SetUBRAtWhichDataIsViewed(s, e) {
    $('#<%=UBRs.ClientID%>').html(s.cpCurrentUbrs);
    $('#<%=SourceLabel.ClientID%>').html(s.cpSourceLabel);
    $('#<%=NotesLabel.ClientID%>').html(s.cpNotesLabel);

    var isVisible = sourceDataNotesRoundPanel.GetClientVisible();
    if (!isVisible)
        sourceDataNotesRoundPanel.SetClientVisible(!isVisible);
}

function onCellClick(columnName, cellValue, htmlId) {
    if (cellValue != "")
        window.open(cellValue, '_blank');
}

function ClearFilters() {
    $("#spinner").attr("style", "display:block");
    var checkSpinner4 = setInterval(function () {
        if (document.getElementById("spinner").style.display == "block") {
            clearInterval(checkSpinner4);
        }
    }, 100);

    //$(".filterTable").each(function () {
    //    var arr = [];
    //    var closestBody;
    //    var itemId;
    //    var headerPosition;
    //    var tableStartPosition;
    //    var tableEndPosition;
    //console.log(DDLCheck);
var DDLCheck = document.querySelectorAll("[class='CheckBoxListItems']");
for (var i = 0; i < DDLCheck.length; i++) {
    var tr = DDLCheck[i].querySelectorAll("tr");
    for (var j = 0; j < tr.length; j++) {
        tr[j].style.display = "block";
        tr[j].querySelector("input").checked = false;
    }
    sortEntireTable(DDLCheck[i].getAttribute("id"));
}

var TextBox = document.querySelectorAll("[class*='ListView_TextBox']");
//console.log(TextBox);
for (var z = 0; z < TextBox.length; z++) {
    TextBox[z].value = "-- Select --";
}
$("td[fieldname*='Report ']").each(function () {
    var isReportToField = $(this).attr("fieldname");
    var reportElement = $(this).children('div').children('div.ListViewBox').children('div').next().children('table').children('tbody').children('tr');
    reportElement.last().children('td').find('input').prop("checked", true);
    reportElement.each(function () {
        var isCheckedReportObject = $(this).children('td').find('input').prop("checked");
        if (isCheckedReportObject && isReportToField == "Report To") {
            $(this).children('td').find('input').attr("disabled", true);
        }
    });

    var selectedDate = $(this).children('div').children('div.ListViewBox').children('div').next().children('table').children('tbody').children('tr').last().children('td').find('input').prop("value");
    selectedDate = selectedDate.replace(" 00:00:00", "");
    $(this).children('div').children('div.ListViewContainer').children('input').prop("value", selectedDate);
    $(this).children('div').children('div.ListViewContainer').children('input').prop("disabled", "disabled");
});

$("#spinner").attr("style", "display:none");
}
},100);
}
</script>
	<dx:ASPxPopupControl ID="aspxRequestUbrSecurityInfo" ClientInstanceName="aspxRequestUbrSecurityInfo" AllowDragging="true" AllowResize="true"
    runat="server" RenderMode="Lightweight" Modal="true" Width="800" Height="620"
    PopupHorizontalAlign="Center" PopupVerticalAlign="Middle" PopupAlignCorrection="Auto" PopupHorizontalOffset="200" PopupVerticalOffset="40"
    ShowPageScrollbarWhenModal="false" CloseAction="CloseButton" HeaderText="Change Request Details">
    <HeaderTemplate>
        <h4>
            <span style="float: left; margin-top: -15px;" class="">Current User UBR Selection</span>
            <span style="float: right; margin-top:15px;">
                <a href="#" onclick="ems.accessRequestShared.CloseSecurityUbrPopup();" style="float: left; font-weight: bold; color: #999999" title="close">x</a>
            </span>
        </h4>
    </HeaderTemplate>
</dx:ASPxPopupControl>

<div id="div2" runat="server">
    <asp:Label ID="ReportTitle" runat="server" CssClass="Header_FromTreelist2003 reportTitle" Text="Title"></asp:Label>
</div>
<dx:Panel ID="SearchPanels" ClientIDMode="Static" runat="server">
    <dx:ASPxRoundPanel ID="ASPxRoundPanelUBR" runat="server" View="Standard" BackColor="#D0ECFE" HeaderText="Business Areas" Width="100%" CssClass="uiPanel">
        <PanelCollection>
            <dx:PanelContent ID="PanelContent1" runat="server">
                <div id="ubrDisplay">
                    <asp:Label ID="UBRLabel" runat="server" Text="Report based on UBRs" />
                    <asp:Label ID="UBRs" runat="server" CssClass="Header_UBR ubrsToReplace"></asp:Label>
                    <dx:ASPxButton ID="btnResetUBRSession" Text="Reset UBRs" AutoPostBack="false" CssClass="resetUbrsButton" runat="server" ClientVisible="false">
                        <ClientSideEvents Click="function(s, e) {ems.accessRequestShared.ResetUBRSession();}" />
                    </dx:ASPxButton>
                    <dx:ASPxButton ID="btnSelectUBR" Text="Edit" Visible="true" CssClass="editUbrsButton" AutoPostBack="false">
                        <ClientSideEvents Click="function(s, e) {ems.accessRequestShared.LoadSecurityUbrPopup('loadSecurityUbrInfo');}" />
                    </dx:ASPxButton>
                    <br /><br />
                    <asp:Label ID="lblAllDescription" runat="server" Text="All - represents all available data within the dataset even if it is not mapped to a cost centre and UBR" Visible="false"
                        CssClass="Header_UBR lblAllDescription"></asp:Label>
                </div>
            </dx:PanelContent>
        </PanelCollection>
    </dx:ASPxRoundPanel>
</dx:Panel>

<dx:ASPxPopupControl ID="ASPxPopupControl2" runat="server" ClientInstanceName="DrillDownWindow"
    CssFilePath="~/App_Themes/Office2003Blue/Web/styles.css"
    SpriteCssFilePath="~/App_Themes/Office2003Blue/Web/sprite.css"
    EnableHotTrack="False" AllowDragging="True" AllowResize="True" CloseAction="CloseButton"
    Height="600px" Width="900px">
    <SizeGripImage Height="16px" Width="16px" />
    <ContentCollection>
        <dx:PopupControlContentControl ID="PopupContentControl1" runat="server">
            <dx:ASPxButton ID="btnPopupAutoExportGridView" runat="server" ClientInstanceName="btnPopupAutoExportGridView" ClientVisible="false" OnClick="btnPopupAutoExportGridView_Click" />
            <asp:UpdatePanel ID="UpdatePanel1" runat="server" OnUnload="ExportUpdatePanel_Unload">
              <ContentTemplate>
    <table borderSpacing="10px" cellSpacing="0">
        <tr>
            <td>
                <dx:ASPxButton ID="btnCsvExport" runat="server" Text="Export to CSV" ClientInstanceName="btnCsvExport"
                    OnClick="btnCsvExport_Click" UseSubmitBehavior="False">
                    <ClientSideEvents Click="function(s,e) {ShowGenerating('drilldowngrid');}" />
                </dx:ASPxButton>
            </td>
        </tr>
    </table>
    <input id="hdnScheduleOnExport" type="hidden" runat="server" value="" />
    <input id="hdnReportScheduledMessage" type="hidden" runat="server" value="" />
    <input id="hdnOverSizedReport" type="hidden" runat="server" value="" />
</ContentTemplate>
</asp:UpdatePanel>

<div id="btnXlsExportMessage">
    Please note this may take some time depending on the size of the export. Please click save when asked.
</div>
<br />
<asp:Label ID="disclaimerMessage" runat="server" CssClass="disclaimerMessage"></asp:Label>

<div id="div" style="width: 900px; height: 650px; overflow: auto;">
    <dx:ASPxGridView ID="ASPxGridView1" runat="server" AutoGenerateColumns="true"
        ClientInstanceName="GridView"
        OnCustomCallback="ASPxGridView1_CustomCallback"
        OnDataBound="ASPxGridView1_DataBound"
        OnBeforeGetCallbackResult="ASPxGridView1_BeforeGetCallbackResult"
        OnCustomColumnDisplayText="ASPxGridView1_CustomColumnDisplayText"
        OnHtmlDataCellPrepared="ASPxGridView1_HtmlDataCellPrepared"
        SpriteCssFilePath="~/App_Themes/Office2003Blue/{0}/sprite.css"
        CssPostfix="Office2003Blue" Font-Size="X-Small" Width="900">
        <Settings ShowFilterRow="True" ShowFilterRowMenu="True" ShowGroupPanel="True" />
        <SettingsBehavior AutoFilterRowInputDelay="0" />
        <SettingsLoadingPanel Mode="Disabled" />
        <ImagesFilterControl>
            <LoadingPanel Url="~/App_Themes/Office2003Blue/Web/Loading.gif" />
        </ImagesFilterControl>
        <Images SpriteCssFilePath="~/App_Themes/Office2003Blue/GridView/sprite.css" >
          </Images>
         <Styles CssFilePath="~/App_Themes/Office2003Blue/GridView/styles.css"
        CssPostfix="Office2003Blue">
    <Header ImageSpacing="5px" SortingImageSpacing="5px" Font-Size="X-Small">
    </Header>
    <Row Font-Size="X-Small"></Row>
    <GroupPanel Font-Size="X-Small"></GroupPanel>
    <LoadingPanel CssClass="loadingClass" ImageSpacing="10px">
    </LoadingPanel>
</Styles>

<ClientSideEvents BeginCallback="function(s,e) {ShowLoading();}"
                  EndCallback="function(s,e) {HideLoading();}" />
</div>
</dx:ASPxGridView>

<dx:PopupControlContentControl>
    <ContentCollection>
        <CloseButtonImage Height="12px" Width="13px" SpriteProperties-CssClass="dxWeb_pcCloseButton_Office2003Blue" />
        <HeaderStyle Font-Size="X-Small" HorizontalAlign="Center">
            <Paddings PaddingRight="6px" />
        </HeaderStyle>
    </ContentCollection>
</dx:ASPxPopupControl>

<dx:ASPxGridViewExporter ID="PopupGridViewExport" GridViewID="ASPxGridView1" runat="server" OnRenderBrick="PopupGridViewExport_RenderBrick"></dx:ASPxGridViewExporter>

<dx:ASPxPopupControl ID="OversizedReportWarningPopup" runat="server" ClientInstanceName="OversizedReportWarningPopup"
    CssFilePath="~/App_Themes/Office2003Blue/Web/styles.css" CssPostfix="Office2003Blue" PopupHorizontalAlign="WindowCenter" PopupVerticalAlign="WindowCenter"
    SpriteCssFilePath="~/App_Themes/Office2003Blue/Web/sprite.css" ShowFooter="true"
    EnableHotTrack="False" AllowDragging="True" AllowResize="True" CloseAction="OuterMouseClick">
    <HeaderTemplate>Oversized Report Warning</HeaderTemplate>
    <ContentCollection>
        <dx:PopupControlContentControl runat="server">
            The report you are trying to generate has over 500,000 rows.<br>
            You can use the filters to filter the report.<br>
            If you wish to download the unfiltered report, please contact one of the EMS administrators listed below:<br>
            <div ID="Requests" runat="server"></div>
        </dx:PopupControlContentControl>
    </ContentCollection>
    <FooterTemplate>
        <dx:ASPxButton ID="closeOversizedReportWarningPopup" runat="server" Text="OK" AutoPostBack="false">
            <ClientSideEvents Click="function() {OversizedReportWarningPopup.Hide();}" />
        </dx:ASPxButton>
    </FooterTemplate>
</dx:ASPxPopupControl>
<div id="spinner" class="spinner" style="display:none;z-index:3000;">
  <div>
    <img id="img-spinner" src="App_Themes/office2003blue/Editors/Loading.gif" alt="Loading"/>
    &nbsp;<span style="font: 9pt Tahoma; font-size: small; color: #487788; position: relative; top: 11px">Loading ...</span>
  </div>
</div>

<div id="reportSpinner" class="spinner reportSpinner" style="display:none;z-index:3000;">
  <div>
    <img id="img-reportSpinner" src="App_Themes/office2003blue/Editors/Loading.gif" alt="Generating Report"/>
    &nbsp;<span style="font: 9pt Tahoma; font-size: small; color: #487788; position: relative; top: 11px">Generating Report ...</span>
  </div>
</div>

<div id="filterWrapper" runat="server">
  <uc1:FilterBoxControl runat="server" ID="filterBoxControl" />
</div>

<dx:ASPxRoundPanel ID="ASPxRoundPanelGenerateReport" runat="server" View="Standard" BackColor="#D0ECFE" HeaderText="Generate Report" Width="100%" CssClass="uiPanel">
  <PanelCollection>
    <dx:PanelContent ID="PanelContent2" runat="server">
      <dx:ASPxButton ID="ASPxButton1" runat="server" Text="Grid View" Visible="true" CssClass="filterButton" AutoPostBack="false">
        <ClientSideEvents Click="function(s, e) { GetGridData(s, e); }"></ClientSideEvents>
      </dx:ASPxButton>
      <dx:ASPxButton ID="ASPxButton2" runat="server" Text="Pivot View" Visible="true" CssClass="filterButton" AutoPostBack="false">
        <ClientSideEvents Click="function(s, e) { GetPivotData(s, e); }"></ClientSideEvents>
      </dx:ASPxButton>
    </dx:PanelContent>
  </PanelCollection>
</dx:ASPxRoundPanel>

<dx:ASPxButton ID="btnAutoExportGridView" runat="server" ClientInstanceName="btnAutoExportGridView" ClientVisible="false" OnClick="btnAutoExportGridView_Click">
</dx:ASPxButton>

<asp:UpdatePanel ID="ExportUpdatePanel" runat="server">
  <ContentTemplate>
    <table class="ExportButtons">
      <tr>
        <td>
          <dx:ASPxButton ID="btnXlsExport" runat="server" Text="Export to Excel" ClientInstanceName="btnXlsExport" OnClick="btnExport_Click" AutoPostBack="false" UseSubmitBehavior="false">
            <ClientSideEvents Click="function(s,e) {ShowGenerating('grid');}"></ClientSideEvents>
          </dx:ASPxButton>
        </td>
      </tr>
    </table>
  </ContentTemplate>
</asp:UpdatePanel>

<dx:ASPxGridView ID="GridViewEditor" 
runat="server" 
ClientInstanceName="gve"
    CssClass="gridview"
    AutoGenerateColumns="true"
    OnCustomCallback="GridviewEditor_CustomCallback"
    OnDataBound="GridviewEditor_DataBound"
    OnBeforeGetCallbackResult="GridviewEditor_BeforeGetCallbackResult"
    OnCustomUnboundColumnData="GridviewEditor_CustomUnboundColumnData"
    OnInitCallback="GridviewEditor_InitCallbackPrepared"
    OnInit="GridviewEditor_Initialize"
    EnableMasterDetail="false"
    SettingsDetail-AllowOnlyOneMasterRowExpanded="true"
    ShowFilterRow="true" ShowFilterRowMenu="true" ShowGroupPanel="false">
    <SettingsPager PageSize="20">
        <SettingsPager PageSize="7, 10, 20, 50" Visible="true" ShowAllItem="true" />
    </SettingsPager>
    <ClientSideEvents BeginCallback="function(s, e) { BeginASPxGridViewCallback(s, e); }"
                      EndCallback="function(s, e) {GETURAttachichNoDatsViewed(s, e);}" />
    <SettingsCommandButton />
</dx:ASPxGridView>

<dx:ASPxGridViewExporter ID="gridExport" GridviewID="GridviewEditor" runat="server"></dx:ASPxGridViewExporter>
<asp:SqlDataSource ID="EditorDataSource" runat="server"></asp:SqlDataSource>

<asp:HiddenField ID="listexportformat" runat="server" Value="1" />
<dx:ASPxPivotGridExporter ID="aspxPivotGridExporter" runat="server" ASPxPivotGridID="aspxPivotGrid"></dx:ASPxPivotGridExporter>

<dx:ASPxButton ID="btnASPxPivotGridExport" runat="server" ClientInstanceName="btnASPxPivotGridExport" CssClass="exportButton"
               Text="Export Pivot to XLS" Width="150px" OnClick="btnASPxPivotGridExport_Click">
</dx:ASPxButton>

<dx:ASPxPivotGrid ID="aspxPivotGrid" runat="server" CssClass=""
    ClientInstanceName="aspxPivotGridClient" EnableCallbackCompression="True" EnableCallbacks="true"
    CustomizationEnabled="false" CustomizationFieldsVisible="false"
    Font-Size="XX-Small">
    <ClientSideEvents />
    <OptionsPager Visible="false"></OptionsPager>
    <OptionsExport ShowFilterHeaders="False" />
</dx:ASPxPivotGrid>

<Styles CssFile="~/App_Themes/Office2003Blue/PivotGrid/styles.css" CssPostfix="cdf">
    <CustomizationFieldHeaderStyle Font-Size="X-Small">
        <Padding PaddingLeft="0" PaddingRight="0" PaddingTop="0" PaddingBottom="0" />
    </CustomizationFieldHeaderStyle>
    <AreaStyle Font-Size="X-Small" Wrap="False" />
    <FieldValueStyle Font-Size="X-Small" Wrap="False" />
    <FieldValueTotalStyle Font-Size="X-Small" />
    <CellStyle Cursor="pointer" Font-Size="X-Small" />
    <TotalCellStyle Font-Size="X-Small" />
    <CustomizationFieldStyle Font-Size="X-Small" />
</Styles>

<ClientSideEvents
    BeginCallback="function(s, e) { BeginAspxPivotGridCallback(s, e); }"
    CustomizationFieldsVisibleChanged="function(s, e) { PivotGridCustomizationFieldsVisibleChanged(s, e); }"
    CellClick="function(s, e) {
        GridView.PerformCallback('D|' + e.ColumnIndex + '|' + e.RowIndex);
        ShowDrillDown();
        var columnIndex = document.getElementById('ColumnIndex'),
            rowIndex = document.getElementById('RowIndex');
        if (!ASPxClientUtils.IsExists(columnIndex)) {
            columnIndex = document.createElement('input');
            rowIndex = document.createElement('input');

            columnIndex.type = 'hidden';
            columnIndex.id = 'ColumnIndex';
            columnIndex.name = 'ColumnIndex';
            rowIndex.type = 'hidden';
            rowIndex.id = 'RowIndex';
            rowIndex.name = 'RowIndex';

            GridView.GetRootTable().appendChild(columnIndex);
            GridView.GetRootTable().appendChild(rowIndex);
        }

        columnIndex.value = e.ColumnIndex;
        rowIndex.value = e.RowIndex;
    }"
    EndCallback="function(s, e) { SetUBRAtWhichDataIsViewed(s, e); }" />
	
	<Images SpriteCssFilePath="~/App_Themes/Office2003Blue/PivotGrid/sprite.css">
    <LoadingPanel Url="~/App_Themes/Office2003Blue/PivotGrid/Loading.gif" />
</Images>
<OptionsCustomization CustomizationWindowHeight="300" />
<OptionsDataField Area="RowArea" />
<OptionsLoadingPanel Text="Loading" />
<StylesPager>
    <CurrentPageNumber Font-Size="X-Small" />
    <PageNumber Font-Size="X-Small" />
    <Summary Font-Size="X-Small" />
</StylesPager>
</dx:ASPxPivotGrid>

<asp:Panel ID="SourceDataNotesPanel" runat="server">
    <dx:ASPxRoundPanel ID="rpRoundPanel" runat="server" Width="100%" ClientInstanceName="sourceDataNotesRoundPanel" ClientVisible="false" CssClass="uiPanel"
        BackColor="#DDECEF" CssFilePath="~/App_Themes/Office2003Blue/Web/styles.css"
        CssPostfix="Office2003Blue" EnableDefaultAppearance="False" SpriteCssFilePath="~/App_Themes/Office2003Blue/Web/sprite.css">
        <HeaderTemplate>
            <table>
                <tr>
                    <td style="white-space: nowrap;">
                        <asp:Label ID="rpHeaderLabel" runat="server" Text="Data Notes"></asp:Label>
                    </td>
                    <td style="width: 1%; padding-left: 5px;">
                        <dx:ASPxButton ID="btnExpandCollapseSourceData" runat="server" Text="+" AllowFocus="False"
                            AutoPostBack="False" Width="20px">
                            <Paddings Padding="1px" />
                            <FocusRectPaddings Padding="0" />
                            <ClientSideEvents Click="OnExpandCollapseButtonClick" />
                        </dx:ASPxButton>
                    </td>
                </tr>
            </table>
        </HeaderTemplate>
        <PanelCollection>
            <dx:PanelContent ID="PanelContent3" runat="server">
                <dx:ASPxPanel ID="ASPxPanel1" runat="server" Width="100%" ClientInstanceName="ContentPanel">
                    <asp:PanelCollection>
    <dx:ASPxPanel ID="PanelContent1" runat="server" Width="100%" ClientInstanceName="ContentPanel1">
        <PanelCollection>
            <asp:Panel ID="PanelContent" runat="server">
                <asp:Label ID="SourceLabel" runat="server"></asp:Label><br />
                <asp:Label ID="NotesLabel" runat="server"></asp:Label>
            </asp:Panel>
        </PanelCollection>
    </dx:ASPxPanel>
</asp:PanelCollection>

<asp:Panel ID="VariancesPanel" runat="server">
    <dx:ASPxRoundPanel ID="Commentary" runat="server" Width="700px" ClientInstanceName="RoundPanel"
        BackColor="#D0ECFF" CssFilePath="~/App_Themes/Office2003Blue/Web/styles.css"
        CssPostfix="Office2003Blue" EnableDefaultAppearance="False" SpriteCssFilePath="~/App_Themes/Office2003Blue/Web/sprite.css">
        <HeaderTemplate>
            <table style="white-space: nowrap;">
                <tr><td><font color="red">(Please note additional commentary on variances at a Silo level will be added here)</font></td></tr>
                <tr><td><asp:Label ID="HeaderLabel" runat="server" Text="Variances & Commentary"></asp:Label></td></tr>
            </table>
        </HeaderTemplate>
        <PanelCollection>
            <dx:PanelContent ID="Content" runat="server">
                <table style="padding-left: 5px;">
                    <tr>
                        <td>
                            <dx:ASPxMemo ID="txtSiloLevelCommentary" runat="server"
                                AutoPostBack="False" Width="400px"
                                CssClass="Padding5" Padding="0"
                                Text="" AllowFocus="False" />
                        </td>
                        <td>
                            <dx:ASPxButton ID="btnSiloLevelCommentary" runat="server" Text="+" 
                                CssClass="Padding5" Padding="0"
                                ClientSideEvents-Click="OnExpandCollapseButtonClick2" />
                        </td>
                    </tr>
                </table>
            </dx:PanelContent>
        </PanelCollection>
    </dx:ASPxRoundPanel>
</asp:Panel>

<PanelCollection>
    <dx:ASPxPanel ID="PanelContent6" runat="server" Width="100%" ClientInstanceName="ContentPanel2" ClientVisible="false">
        <PanelCollection>
            <asp:Panel ID="PanelContent7" runat="server">
                <asp:Label ID="OptionsHeaderLabel" Text="Variance Options" runat="server" />
               <table>
  <tr>
    <td>Select Period - </td>
    <td>
      <asp:RadioButtonList ID="PeriodRadio" runat="server" Font-Size="Small" RepeatDirection="Horizontal" CellSpacing="0" AutoPostBack="True">
        <asp:ListItem Value="Month" Text="Month" Selected="True" />
        <asp:ListItem Value="Quarter" Text="Quarter" />
      </asp:RadioButtonList>
    </td>
  </tr>
  <tr>
    <td>Period From - </td>
    <td>
      <asp:DropDownList ID="DropDownList_Period1" runat="server"></asp:DropDownList>
    </td>
  </tr>
  <tr>
    <td>Period To - </td>
    <td>
      <asp:DropDownList ID="DropDownList_Period2" runat="server"></asp:DropDownList>
    </td>
  </tr>
  <asp:RadioButtonList ID="CountryRadio" runat="server" Font-Size="Small" RepeatDirection="Horizontal" CellSpacing="0" AutoPostBack="True" Visible="false">
    <asp:ListItem Value="Yes" Text="Yes" Selected="True" />
    <asp:ListItem Value="No" Text="No" />
  </asp:RadioButtonList>
</table>

<asp:Button ID="SubmitVariances" runat="server" Text="Submit" />

<asp:Label ID="VariancesLabel" runat="server"></asp:Label>

<dx:ASPxTreeList ID="TreeListVariances" runat="server" AutoGenerateColumns="False" Width="650px" OnHtmlDataCellPrepared="ASPxTreeList1_HtmlDataCellPrepared" EnableCallbacks="False" KeyFieldName="ID" ParentFieldName="ParentID" BackColor="#D8DCEF">
  <Settings ShowColumnHeaders="False" />
  <Columns>
    <dx:TreeListTextColumn Caption="Text" FieldName="Text" Visible="True" VisibleIndex="0" Width="500px">
      <CellStyle Wrap="True" />
    </dx:TreeListTextColumn>
    <dx:TreeListTextColumn Caption="Url" FieldName="Url" VisibleIndex="1" Visible="False" >
    <dx:TreeListTextColumn Caption="Tooltip" FieldName="Tooltip" Visible="False" VisibleIndex="2" >
  </TreeListTextColumn>
   </Columns>
<Styles>
    <Indent BackColor="#DDECF9" >
	</Indent>
    <IndentWithButton BackColor="#DDECF9" >
	</IndentWithButton>
    <TreeLineRoot BackColor="#DDECF9" >
	</TreeLineRoot>
    <Node BackColor="#DDECF9" >
	</Node>
</Styles>
</dx:ASPxTreeList>
</dx:PanelContent>
</PanelCollection>
</dx:ASPxPanel>
</dx:PanelContent>
</PanelCollection>
</dx:ASPxRoundPanel>
</asp:Panel>

<asp:Label ID="Label2" runat="server"></asp:Label>
<br />
<asp:Label ID="Label1" runat="server"></asp:Label>
<br />

<dx:ASPxCallback ID="resetUBRsSession" ClientInstanceName="resetUBRsSession" runat="server" OnCallback="resetUBRsSession_Callback">
    <ClientSideEvents EndCallback="function(s, e){ResetSetUBRAtViewed(s, e);} " />
</dx:ASPxCallback>

<input id="hdnShowGridView" type="hidden" runat="server" value="false" />
<input id="hdnExportReportType" type="hidden" runat="server" value="" />
<br />

<script type="text/javascript" src="Scripts/accessRequestShared.js?ver=3.4"></script>
</asp:Content>