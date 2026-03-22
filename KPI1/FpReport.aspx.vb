Imports System.Data
Imports DevExpress.Web
Imports DevExpress.Web.ASPxGridView
Imports DevExpress.Web.ASPxTreeList
Imports DevExpress.Web.ASPxHtmlEditor
Imports DevExpress.XtraTreeList
Imports DevExpress.Web.Data
Imports System.Data.SqlClient
Imports System.Data.Common
Imports System.Diagnostics
Imports System.Collections.Generic
Imports System.Collections
Imports System.Web.UI.WebControls
Imports System.Web.UI.HtmlControls
Imports Microsoft.SqlServer
Imports System.Data.Linq
Imports EMS.Helper
Imports EMS.Helper.ReportTokenHelper
Imports EMS.Logger.LogHelper
Imports ADUVO.UTILITIES
Imports EMS.Common
Imports DevExpress.XtraPivotGrid
Imports System.ComponentModel
Imports DevExpress.Data.PivotGrid
Imports System.Threading.Tasks
Imports DevExpress.Web.Internal
Imports EMS.BusinessLogic
Imports DevExpress.Office.Internal
Imports DevExpress.XtraRichEdit.Export.OpenDocument

Public Class FpReport


    Inherits System.Web.UI.Page

    Public Property _ubrMgr As IUbrMgr
    Public Property DevExpressRequestHelper As Object
    Public Property ReportTokenHelper As Object
    Public Property Maddy As Object
    Public Property UsageTracker As Object
    Public Property DataManager As Object
    Public Property Requestees As Object
    Private m_AutoEditForm As Boolean = False
    Private m_StoredProcCommandTimeout As Integer = 600

    Private Const PrimaryTableAlias As String = "T"
    Private Const UnselectedDropdownValue As String = "EMS_All"
    Private Const UnselectedDropdownDisplayName As String = "[All]"
    Private Const NullDropdownValue As String = "EMS_Null"
    Private Const NullDropdownDisplayName As String = "[Unknown]"

    'Private sd As FRSessionData

    'Private sd As FRSessionData

    Private m_RegenerateSessionData As Boolean = False
    Dim m_ReportType As String
    Dim m_ShowDisclaimer As Boolean
    Dim m_IsUBRRowArea As Boolean

    Dim m_GridViewHeader As String
    Dim m_RaggingRules As DataTable

    Private m_userId As Integer
    Private m_DataSourceId As Integer
    Private m_TableId As Integer
    Private m_TableName As DBTableSpecifier
    Private m_ShowIdentityColumns As Boolean
    Private m_Description As String
    Private m_ForeignTablesExtension As String
    Private m_ShowFilterBox As Boolean
    Private m_IsStoredProc As Boolean
    Private m_EditMode As String
    Private m_ShowFilterRow As Boolean
    Private m_FilterByUserUBR As Boolean
    Private m_CustomScript As String

    Private m_IsInternalGridCallback As Boolean
    Private m_IsExternalFilterCallback As Boolean
    Private m_IsExportCallback As Boolean
    Private m_IsAutoExportCallback As Boolean

    Private m_PivotViewDataTable As String
    Private m_PivotQuery As String

    Dim m_ReportId As Integer
    Dim m_ReportTitle As String
    Dim m_ShowUBRs As Boolean
    Dim m_forceFullUBRAccess As Boolean
    Dim m_GridHyperLinkColumnFieldName As String

    Dim m_GridViewSourceIsStoredProc As Boolean
    Dim m_GridViewDataTable As String
    Dim m_PivotViewReportDateFieldName As String
    Dim m_UBRSensitive As Boolean

    'Private m_PivotViewReportDateFieldName As String
    'Private m_UBRSensitive As Boolean
    Dim m_GridViewReportDateFieldName As String
    Dim m_AmendedUBRs As String
    Dim m_UBRs As String
    Dim m_MinUbrLevel As Integer
    Dim m_FilteredList As Integer

    ' Report level (Nullable so page defaults aren't overwritten unless True or False specified in DB field)
    Dim showColumnGrandTotals As Nullable(Of Boolean)
    Dim showRowGrandTotals As Nullable(Of Boolean)
    Dim showColumnTotals As Nullable(Of Boolean)
    Dim showRowTotals As Nullable(Of Boolean)
    Dim showDataFieldsAsColumns As Nullable(Of Boolean)
    Dim showDataHeaders As Nullable(Of Boolean)
    Dim showColumnHeaders As Nullable(Of Boolean)
    Dim showColumnGrandTotalHeader As Nullable(Of Boolean)
    Dim showPivotFieldList As Nullable(Of Boolean)
    Dim showFilterHeaders As Nullable(Of Boolean)
    Dim showOnlyAvailableItems As Nullable(Of Boolean)

    Dim m_collapsePreviousYearsField As DevExpress.Web.ASPxPivotGrid.PivotGridField = Nothing

    ' This is used to allow a field in a pivot view to map to a field in the grid view with a different name
    Dim pivotToGridFieldNameMap As Dictionary(Of String, String)

    ' Build a list of all fields that need to be collapsed for specific values after binding
    Dim m_collapsedFieldValues As Dictionary(Of DevExpress.Web.ASPxPivotGrid.PivotGridField, String) = New Dictionary(Of DevExpress.Web.ASPxPivotGrid.PivotGridField, String)

    Private m_TableFieldDefinitions As DataTable
    Private m_foreignTableFields() As DataRow
    Private pivotGridCallbackParams As Object
    Private resetUBRSession As Object

    ' References
    Public Enum ReportType
        Pivot = 1
        Grid = 2
    End Enum

    ' References
    Public Enum ReportType
        Pivot = 1
        Grid = 2
    End Enum

#Region "Page Life Cycle Events"
    Protected Sub Page_Init(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Init


        ' Clear the sessions on the page
        If (Not Page.IsCallback And Not Page.IsPostBack) Then
            Session.Remove("ReportCountMax")
            Session.Remove("ReportType")
            Session.Remove("GridViewParams")
            Session.Remove("ScheduleForDownloadSQL")
            Session.Remove("GridViewHeader")
            Session.Remove("PivotViewDataTable")
            Session.Remove("GridViewDataTable")
            Session.Remove("PivotViewReportDateFieldName")
            Session.Remove("GridViewReportDateFieldName")
            Session.Remove("ReportId")
            Session.Remove("DataSourceId")
            Session.Remove("RagingRules")
            Session.Remove("ShowUBRs")
            Session.Remove("UBRSensitive")
            Session.Remove("GridViewSourceListStoredProc")
            Session.Remove("ShowDisclaimer")
            Session.Remove("ForceFullBRAccess")
            Session.Remove("PivotToGridFieldNameMap")
            Session.Remove("CountryList")
            Session.Remove("DS")
            Session.Remove("GridViewCmd")
            Session.Remove("ReportCount")
            Session.Remove("ScheduleOnExport")
            Session.Remove("ScheduleForDownloadFilterExpression")
        End If

        ' Protect against session timeouts for callbacks
        If Session Is Nothing Then
            Throw New SessionTimeoutException()
        End If

        m_userId = Session("ID")

        ' Get some callback control flags
        m_IsExternalFilterCallback = DevExpressRequestHelper.IsGridExternalFilterRelatedCallback(GridViewEditor)
        m_IsInternalGridCallback = DevExpressRequestHelper.IsGridRelatedCallback(GridViewEditor) And Not m_IsExternalFilterCallback
        m_IsExportCallback = DevExpressRequestHelper.IsControlRelatedPostback(btnXlsExport)
        m_IsAutoExportCallback = DevExpressRequestHelper.IsControlRelatedPostback(btnAutoExportGridView) Or IsControlRelatedPostback(btnPopupAutoExportGridView)

        ' Get the report type from the querystring
        m_ReportType = Request.QueryString("r").ToLower()

        GetSourceDefinition()

        ' Build the datasource controls if required for column lookups
        'BuildLookupDataSources()

        If (m_DataSourceId > 0) Then
            If Not SecurityHelper.CanUserAccessDataSourceForEditing(Session("ID"), m_DataSourceId) Then
                Throw New ApplicationException("User Unauthorized")
            End If
        End If

        If Not IsPostBack Or m_IsExportCallback Or m_IsAutoExportCallback Then
            filterBoxControl.FilterSetId = m_FilterSetId
            filterBoxControl.ReportDataSourceTable = m_GridViewDataTable
            filterBoxControl.BuildFilterPanel()
            Session("FilterSetId") = m_FilterSetId
            Session("FilterRowCount") = filterBoxControl.GetRowCount()

            ' Set the message displayed when a report is scheduled
            Dim reportSchedulingMessage As String = ConfigurationManager.AppSettings("ReportSchedulingMessage")
            hdnReportScheduledMessage.Value = reportSchedulingMessage
        End If

        'If (m_AutoEditForm) Then
        '   BuildEditForm()
        'End If

        ' Initialise the Report Tokens
        Dim reportTokens As List(Of ReportToken) = New List(Of ReportToken) From {
    New ReportToken("Max", 1, AddressOf ProcessMaxDateToken),
    New ReportToken("IfCriteriaEquals", 2, AddressOf ProcessIfCriteriaEqualsToken),
    New ReportToken("JobDate", 1, AddressOf ProcessLastJobDateToken)
}

        ' Replace any tokens in the report title
        Try
            m_ReportTitle = ReportTokenHelper.ReplaceTokens(m_ReportTitle, reportTokens)
        Catch ex As Exception
            LogException(Maddy.Logger.ExceptionSeverity.Low, User.Identity.Name, "", ex.Message)
        End Try

        ' Set report title
        ReportTitle.Text = m_ReportTitle

        ' Register custom script if not a grid callback
        If Not (IsCallback And DevExpressRequestHelper.IsGridRelatedCallback(GridViewEditor)) Then
            If Not String.IsNullOrEmpty(m_CustomScript) Then
                Dim customEffectsScript As String = m_CustomScript
                ClientScript.RegisterClientScriptBlock(Me.GetType(), "CustomSurveyScript", customEffectsScript, True)
            End If
        End If

    End Sub

    Private Function ProcessLastJobDateToken() As Object
        Throw New NotImplementedException()
    End Function

    Private Function ProcessIfCriteriaEqualsToken() As Object
        Throw New NotImplementedException()
    End Function

    Private Function ProcessMaxDateToken() As Object
        Throw New NotImplementedException()
    End Function

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load

        If GridViewEditor.IsCallback Then
            Session("IsGridViewEditorCallback") = True
        ElseIf aspxPivotGrid.IsCallback Or ASPxGridView1.IsCallback Then
            Session("IsGridViewEditorCallback") = False
        End If

        ' Only process callbacks if from controls on this content page
        If IsCallback And Not (DevExpressRequestHelper.IsGridRelatedCallback(GridViewEditor) Or
        DevExpressRequestHelper.IsPivotGridRelatedCallback(aspxPivotGrid) Or
        DevExpressRequestHelper.IsGridRelatedCallback(ASPxGridView1)) And Not resetUBRsSession.IsCallback Then Return

        ' Get the report type from the querystring
        m_ReportType = Request.QueryString("r").ToLower()

        If Not IsPostBack And Not IsCallback Then
            UsageTracker.WriteLog(m_userId, m_TableId, UsageTracker.EventType.GridView)

            Dim reportCountMax As Integer = DataManager.GetDBValue("EXEC sp_ScheduledReportGetMaxCount '" & m_ReportType.ToLower.Replace(";", "").Replace("delete", ""))
            Session("ReportCountMax") = reportCountMax

            Dim overSizeRowCount = DataManager.GetDBValue("SELECT [Value] FROM WebApp.Settings WHERE [Key] = 'OverSizeReportCount'")
            Session("OverSizeReportCount") = overSizeRowCount

            Dim oversizeReportRequestees = DataManager.GetDBValue("SELECT [Value] FROM WebApp.Settings WHERE [Key] = 'OversizeReportRequestees'")
            Session("OversizeReportRequestees") = oversizeReportRequestees

            If Not oversizeReportRequestees Is Nothing Then
                If Session("OversizeReportRequestHtml") Is Nothing Then
                    Dim oversizeReportRequesteesArray = Session("OversizeReportRequestees").ToString().Split(",")
                    Dim oversizeReportRequestHtml = ""
                    For Each requestee In oversizeReportRequesteesArray
                        oversizeReportRequestHtml &= "<a href='mailto:" & requestee & "'>" & requestee & "</a>, "
                    Next
                    oversizeReportRequestHtml = oversizeReportRequestHtml.Substring(0, oversizeReportRequestHtml.Length - 2)
                    Session("OversizeReportRequestHtml") = oversizeReportRequestHtml
                End If
                Requestees.InnerHtml = Session("OversizeReportRequestHtml")
            End If
        End If
        If Page.IsPostBack Then
            m_ReportType = Session("ReportType")
        End If

        Dim isPivotGridCallback As Boolean = aspxPivotGrid.IsCallback
        Dim isPivotExportPostback As Boolean = IsControlRelatedPostback(btnASPxPivotGridExport)

        Dim isDrillDownGridExportPostback As Boolean = IsControlRelatedPostback(btnCsvExport)
        Dim isDrillDownGridExportButtonPostback As Boolean = IsControlRelatedPostback(btnPopupAutoExportGridView)
        Dim isDrillDownGridFilterCallback As Boolean = IsControlRelatedCallback(ASPxGridView1, "FILTER")
        Dim isDrillDownGridSortCallback As Boolean = IsControlRelatedCallback(ASPxGridView1, "SORT")
        Dim isDrillDownGridCustomCallback As Boolean = IsControlRelatedCallback(ASPxGridView1, "CUSTOMCALLBACK")
        Dim isDrillDownGridCallback As Boolean = ASPxGridView1.IsCallback

        Dim isGridExportPostback As Boolean = IsControlRelatedPostback(btnXlsExport)
        Dim isGridExportButtonPostback As Boolean = IsControlRelatedPostback(btnAutoExportGridView)
        Dim isGridFilterCallback As Boolean = IsControlRelatedCallback(GridViewEditor, "FILTER")
        Dim isGridSortCallback As Boolean = IsControlRelatedCallback(GridViewEditor, "SORT")
        Dim isGridCallback As Boolean = GridViewEditor.IsCallback

        ASPxPopupControl2.HeaderText = m_GridViewHeader

        Dim callbackParameterString = Request.Params("__CALLBACKPARAM")
        Dim callbackParameters() As String = ExtractCallbackParameters(callbackParameterString)
        Dim externalFilters() As String = GetExternalFilterCallbackParameters(callbackParameters)

        If Not IsPostBack Then
            SetPivotViewFields()
            GetDrillDownUIRBAccess()
        ElseIf isPivotGridCallback Or isPivotExportPostback Or isDrillDownGridCallback Or isDrillDownGridExportPostback Then
            GetPivotViewSessionFields()
            ConfigureFullUBRAccess()

            m_PivotQuery = BuildPivotViewQuery(externalFilters, ReportType.Pivot)
            SetPivotGridDataSource(m_PivotQuery)

            If isDrillDownGridExportPostback Or ASPxGridView1.IsCallback Then
                BuildGridView(ASPxGridView1)
            End If

        ElseIf GridViewEditor.IsCallback Or isGridExportPostback Or isGridExportButtonPostback Then
            LoadGridViewData(GridViewEditor, externalFilters, DataHelper)
        End If

        ' Reset UBR in session to user access
        If resetUBRSession.IsCallback Then
            ResetUBRFilters()
        End If

        If IsCallback Then
            SetExistingUBRDisplayOnCallback(GridViewEditor.IsCallback, aspxPivotGrid.IsCallback, resetUBRSession.IsCallback)
        Else
            SetExistingUBRDisplayOnLoad()
        End If

        WireSourceDataNotesAndVariances(GridViewEditor.IsCallback, aspxPivotGrid.IsCallback)

        ' Position the pivot view field list
        If Not IsPostBack Or isPivotGridCallback Then
            aspxPivotGrid.CustomizationFieldsVisible = True
            aspxPivotGrid.CustomizationFieldsTop = 425
            aspxPivotGrid.CustomizationFieldsLeft = 900
            Dim rowCount As Integer = Session("FilterRowCount")
            aspxPivotGrid.CustomizationFieldsTop += rowCount * 21

        End If
        ' Align panels
        Dim appService As ApplicationService = New ApplicationService()
        Dim panelWidth As String = appService.GetSetting(Of String)("Report.PanelMinWidth", Nothing)
        If (panelWidth IsNot Nothing) Then
            SearchPanels.Style.Add("Min-Width", panelWidth)
            SourceDataNotesPanel.Style.Add("Width", panelWidth)
        End If
    End Sub

    Private Sub WireSourceDataNotesAndVariances(isCallback1 As Boolean, isCallback2 As Boolean)
        Throw New NotImplementedException()
    End Sub

    Private Sub SetExistingUBRDisplayOnLoad()
        Throw New NotImplementedException()
    End Sub

    Private Sub SetExistingUBRDisplayOnCallback(isCallback1 As Boolean, isCallback2 As Boolean, isCallback3 As Object)
        Throw New NotImplementedException()
    End Sub

    Private Sub ResetUBRFilters()
        Throw New NotImplementedException()
    End Sub

    Private Sub SetPivotGridDataSource(m_PivotQuery As String)
        Throw New NotImplementedException()
    End Sub

    Private Sub ConfigureFullUBRAccess()
        Throw New NotImplementedException()
    End Sub

    Private Sub GetDrillDownUIRBAccess()
        Throw New NotImplementedException()
    End Sub

    Private Sub SetPivotViewFields()
        Throw New NotImplementedException()
    End Sub

    Private Function IsControlRelatedCallback(aSPxGridView1 As ASPxGridView, v As String) As Boolean
        Throw New NotImplementedException()
    End Function

    Private Function IsControlRelatedPostback(btnASPxPivotGridExport As ASPxButton) As Boolean
        Throw New NotImplementedException()
    End Function
#End Region

    Private Sub LoadGridViewData(gridView As ASPxGridView, externalFilters As String(), dataHelper As DataHelper)
        Dim reportSQL As String = BuildPivotViewQuery(externalFilters, ReportType.Grid)
        Dim reportData As DataSet = dataHelper.GetDataset(reportSQL)
        Session("ScheduleOnExport") = False
        Session("ScheduleForDownloadSQL") = reportSQL.ToString

        gridView.Columns.Clear()
        gridView.AutoGenerateColumns = True
        gridView.KeyFieldName = String.Empty
        gridView.DataSource = reportData
        gridView.DataBind()
    End Sub

    Private Function BuildPivotViewQuery(externalFilters() As String, grid As Object) As String
        Throw New NotImplementedException()
    End Function

#Region "Popup Grid Events"
    Protected Sub ASPxGridView_CustomCallback(sender As Object, e As ASPxGridViewCustomCallbackEventArgs)
        Try
            Dim callbackParameters() As String = ExtractCallbackParameters(e.Parameters)
            Dim externalFilters() As String = GetExternalFilterCallbackParameters(callbackParameters)

            GetPivotViewSessionFields()

            If pivotGridCallbackParams.Count > 0 Then
                If callbackParameters.Count > 0 Then
                    LoadPivotViewCellDrilldownDataIntoSession(callbackParameters)
                    BuildGridView(ASPxGridView1)
                End If
            End If

            ' Clear filters & set to first page of data
            ASPxGridView1.FilterExpression = ""
            ASPxGridView1.PageIndex = 0

        Catch ex As Exception
            ' Exception handling logic here
            LogException(Maddy.Logger.ExceptionSeverity.Unhandled, Session("UserName"), "", ex)
            Throw
        End Try
    End Sub

    Private Sub LogException(unhandled As Object, v1 As Object, v2 As String, ex As Exception)
        Throw New NotImplementedException()
    End Sub

    Private Function ExtractCallbackParameters(parameters As String) As String()
        Throw New NotImplementedException()
    End Function

    Private Function GetExternalFilterCallbackParameters(callbackParameters() As String) As String()
        Throw New NotImplementedException()
    End Function

    Private Sub BuildGridView(aSPxGridView1 As ASPxGridView)
        Throw New NotImplementedException()
    End Sub

    Private Sub LoadPivotViewCellDrilldownDataIntoSession(callbackParameters() As String)
        Throw New NotImplementedException()
    End Sub

    Private Sub GetPivotViewSessionFields()
        Throw New NotImplementedException()
    End Sub

    Protected Sub ASPxGridView1_DataBound(sender As Object, e As EventArgs)
        SaveDrillDownGridRowsAndFilterToSession()
    End Sub

    Private Sub SaveDrillDownGridRowsAndFilterToSession()
        Throw New NotImplementedException()
    End Sub

    Protected Sub ASPxGridView1_BeforeGetCallbackResult(sender As Object, e As EventArgs)
        SaveDrillDownGridRowsAndFilterToSession()
    End Sub

    Protected Sub ASPxGridView1_CustomColumnDisplayText(sender As Object, e As ASPxGridViewColumnDisplayTextEventArgs)
        If TypeOf e.Column Is DevExpress.Web.GridViewDataColumn Then
            If e.Column.FieldName = "P2P" Then
                If e.Value = "True" Then
                    e.DisplayText = "Yes"
                Else
                    e.DisplayText = "No"
                End If
            End If
        End If
    End Sub

    Protected Sub ASPxGridView1_HtmlDataCellPrepared(sender As Object, e As ASPxGridViewTableDataCellEventArgs)
        If e.DataColumn.FieldName = m_GridHyperLinkColumnFieldName Then
            Dim link As HyperLinkDisplayControl = e.Cell.Controls(0)
            If link IsNot Nothing Then
                link.ToolTip = e.CellValue.ToString()
                e.Cell.ToolTip = e.CellValue.ToString()
                e.Cell.Style.Add(HtmlTextWriterStyle.Cursor, "pointer")

                Dim htmlId As String = String.Format("cell_{0}_{1}", e.VisibleIndex, e.DataColumn.FieldName)
                Dim cellClickHandler As String = String.Format("onCellClick('{0}', '', '{1}', '', '{2}')", e.DataColumn.FieldName, e.GetValue(e.DataColumn.FieldName), htmlId)
                e.Cell.Attributes.Add("onclick", cellClickHandler)
                e.Cell.Attributes.Add("id", htmlId)
            End If

        End If
    End Sub
#End Region

#Region "Popup Grid Export Events"
    Protected Sub btnCsvExport_Click(sender As Object, e As EventArgs)
        SaveQueryWithGridFiltersToSession(ASPxGridView1.FilterExpression)

        If ExportHelper.GenerateOrScheduleReport(Me.Page, ExportHelper.ExportFormat.CSV, m_ReportType, PopupGridViewExport, m_ShowDisclaimer) Then
            UsageTracker.WriteLog(m_userId, m_ReportId, UsageTrackerEnums.EventType.ReportGenerated)
        Else
            UsageTracker.WriteLog(m_userId, m_ReportId, UsageTrackerEnums.EventType.ReportScheduled)
        End If
    End Sub

    Private Sub SaveQueryWithGridFiltersToSession(filterExpression As String)
        Throw New NotImplementedException()
    End Sub

    Protected Sub btnPopupAutoExportGridView_Click(sender As Object, e As EventArgs)
        ExportHelper.WriteGeneratedReportToResponse(Me.Page, m_ReportType)
    End Sub

    ''' <summary>
    ''' With DevExpress 15.1.3, ASP.NET update panels are unregistered on unload,
    ''' so we manually register it again on unload.
    ''' </summary>
    Protected Sub ExportUpdatePanel_Unload(sender As Object, e As EventArgs)
        Me.RegisterUpdatePanel(TryCast(sender, UpdatePanel))
    End Sub

    Protected Sub PopupGridViewExport_RenderBrick(sender As Object, e As ASPxGridViewExportRenderingEventArgs)
        If e.RowType = GridViewRowType.Data Then
            Dim dataColumn As GridViewDataColumn = e.Column
            If dataColumn IsNot Nothing AndAlso dataColumn.FieldName = m_GridHyperLinkColumnFieldName Then
                e.TextValue = "=HYPERLINK(ENCODEURL(""" & e.GetValue(m_GridHyperLinkColumnFieldName).ToString() & """), ""i"")"
            End If
        End If
    End Sub
#End Region

#Region "Grid View Events"
    Protected Sub GridViewEditor_CustomCallback(sender As Object, e As ASPxGridViewCustomCallbackEventArgs)
        Dim gv As ASPxGridView = CType(sender, ASPxGridView)

    End Sub

#Region "Grid View Events"
    Protected Sub GridViewEditor_DataBound(sender As Object, e As EventArgs)
        SaveGridRowsAndFilterToSession()
    End Sub

    Protected Sub GridViewEditor_BeforeGetCallbackResult(sender As Object, e As EventArgs)
        SaveGridRowsAndFilterToSession()
    End Sub

    Protected Sub GridViewEditor_CustomUnboundColumnData(sender As Object, e As ASPxGridViewColumnDataEventArgs)
        If e.Column.FieldName = "TodaysDate" Then
            e.Value = DateTime.Now.Year
        End If
    End Sub

    Protected Sub GridViewEditor_HtmlDataCellPrepared(sender As Object, e As ASPxGridViewTableDataCellEventArgs)
        Dim cellValue As String = Nothing
        Dim columnName As String = e.DataColumn.FieldName
        Dim setToColourName As String = Nothing

        If e.CellValue IsNot Nothing Then
            cellValue = e.CellValue.ToString()
        End If

        'columnName = columnName.Replace("'", "&#39")

        'If Not sd.RaggingRules Is Nothing Then
        '    For Each row As DataRow In sd.RaggingRules.Select("FieldName='" & columnName & "'")
        '        Dim isEqual As Boolean = Convert.ToBoolean(row("IsEqual"))
        '        Dim isUpperLimit As Boolean = Convert.ToBoolean(row("IsUpperLimit"))
        '        Dim testValue As String = row("Value")
        '        Dim colourName As String = row("ColourName"))

        '        If isUpperLimit Then
        '            If isEqual Then
        '                If (cellValue <= testValue) Then setToColourName = colourName
        '            Else
        '                If (cellValue < testValue) Then setToColourName = colourName
        '            End If
        '        Else
        '            ...

        If Not setToColourName Is Nothing Then
            e.Cell.BackColor = System.Drawing.Color.FromName(setToColourName)
        End If
    End Sub

    Protected Sub GridViewEditor_CellEditorInitialize(sender As Object, e As ASPxGridViewEditorEventArgs)
        If TypeOf e.Editor Is ASPxComboBox Then
            Dim combo As ASPxComboBox = e.Editor
            combo.DataBindItems()
            combo.Items.Insert(0, New ListEditItem("[Null]", Nothing
        End If
    End Sub

End Class


#End Region

'#Region "Grid View Export Events"
'Protected Sub btnExport_Click(ByVal sender As Object, ByVal e As EventArgs)
'    SaveQueryWithGridFiltersToSession(GridViewEditor.FilterExpression)

'    If ExportHelper.GenerateOrScheduleReport(Me.Page, ExportHelper.ExportFormat.CSV, m_ReportType, gridExport, m_ShowDisclaimer) Then
'        UsageTracker.WriteLog(m_userId, m_TableId, UsageTracker.EventType.ReportGenerated)
'    Else
'        UsageTracker.WriteLog(m_userId, m_TableId, UsageTracker.EventType.ReportScheduled)
'    End If
'End Sub
'#End Region

'Private Sub SaveQueryWithGridFiltersToSession(gridFilterExpression As String)
'    Dim op As DevExpress.Data.Filtering.CriteriaOperator = DevExpress.Data.Filtering.CriteriaOperator.Parse(gridFilterExpression)
'    Dim filterExpression As String = DevExpress.Data.Filtering.CriteriaToWhereClauseHelper.GetDataSetWhere(op)
'    Dim scheduledString As String = Session("ScheduleForDownloadSQL")

'    If Not String.IsNullOrEmpty(filterExpression) Then
'        If Session("IsGridViewEditorCallBack") Then
'            scheduledString &= " AND " & filterExpression
'        Else
'            If Session("hasAdditionalFilter") = True Then
'                scheduledString = scheduledString.Remove(scheduledString.Length - 1, 1) & " AND " & filterExpression.Replace("""", """""").Replace("#", """""") & """"
'            Else
'                scheduledString &= "," & """ & filterExpression.Replace("""", """""").Replace("#", """""") & """"
'            End If
'        End If
'    End If

'    Session("ScheduleForDownloadSQL") = scheduledString
'End Sub

'Protected Sub btnAutoExportGridView_Click(sender As Object, e As EventArgs)
'    ExportHelper.WriteGeneratedReportToResponse(Me.Page, m_ReportType)
'End Sub		


'		#Region "AspxPivotGrid Events"

'Protected Sub aspxPivotGrid_CustomJSProperties(sender As Object, e As CustomJSPropertiesEventArgs)
'    Dim strSortMessage As String = ""
'    Dim strFilterMessage As String = ""
'    Dim strDelimiter = ""

'    If e.Properties.ContainsKey("cpSortOrder") Then
'        e.Properties("cpSortOrder") = "Report sorted on - " & strSortMessage
'    Else
'        e.Properties.Add("cpSortOrder", "Report sorted on - " & strSortMessage)
'    End If

'    If e.Properties.ContainsKey("cpFilterOrder") Then
'        e.Properties("cpFilterOrder") = "Report filtered on - " & strFilterMessage
'    Else
'        e.Properties.Add("cpFilterOrder", "Report filtered on - " & strFilterMessage)
'    End If
'End Sub

'Protected Sub aspxPivotGrid_CustomCellDisplayText(sender As Object, e As ASPxPivotGrid.PivotCellDisplayTextEventArgs)
'    If m_ReportType = "rex" Then
'        If Not e.ColumnField Is Nothing AndAlso e.ColumnField.Caption = "Year" AndAlso e.DataField.Caption = "NUA SQM" Then
'            Dim source1 As PivotSummaryDataSource = e.CreateSummaryDataSource()
'            Dim cnt As Integer = 0
'            Dim sum As Decimal = 0D

'            Dim CountOfIndex As Integer = 0
'            Dim IndexOfSQM As Integer = 0

'            For Each d As PropertyDescriptor In CType(source1, ITypedList).GetItemProperties(Nothing)
'                If d.DisplayName = "NUA SQM" Then
'                    IndexOfSQM = CountOfIndex
'                End If
'                CountOfIndex += 1
'                Label1.Text &= d.DisplayName & " index is " & IndexOfSQM & " country is " & "<br>"
'            Next
'        End If
'         If e.DataField.Caption = "NUA SQM" Then
'    If e.RowField Is aspxPivotGrid.Fields("fieldRegion") Then
'        ' Calculate Row Average
'        Dim source As PivotSummaryDataSource = e.CreateSummaryDataSource()
'        e.DisplayText = CalculateAverage(source, aspxPivotGrid.Fields("fieldCountry"))
'        e.DisplayText = 5 & "xx" & e.ColumnField.Caption & e.RowFieldIndex & CalculateAverage(source, aspxPivotGrid.Fields("fieldCountry"))
'    ElseIf e.ColumnField.Caption = "Year" Then
'        If e.RowField.Caption = "Country" Then
'            ' Calculate Normal Average
'            Dim source As PivotSummaryDataSource = e.CreateSummaryDataSource()
'            e.DisplayText = CalculateAverage(source, aspxPivotGrid.Fields("fieldMonth"))
'        Else
'            Dim source As PivotSummaryDataSource = e.CreateSummaryDataSource()
'            e.DisplayText = "xx" & CalculateAverage(source, aspxPivotGrid.Fields("fieldRegion"))
'        End If
'    End If
'End If
'End Sub

'Protected Sub aspxPivotGrid_FieldValueDisplayText(sender As Object, e As ASPxPivotGrid.PivotFieldDisplayTextEventArgs)
'    If Not e.DataField Is Nothing Then
'        If Not e.DataField.Tag Is Nothing Then
'            If Not e.Field Is Nothing AndAlso Not e.DataField Is Nothing Then
'                If e.Field.Caption = "Year" Then
'                    If e.ValueType = PivotGridValueType.Total AndAlso
'                       e.IsColumn AndAlso
'                       e.DataField.SummaryType = PivotSummaryType.Custom AndAlso
'                       e.DataField.Tag("SummaryType") = "MonthlyAverage" AndAlso
'                       e.DataField.TotalsVisibility = PivotTotalsVisibility.CustomTotals Then
'                        e.DisplayText = e.Value.ToString() & " Average"
'    Else
'        If e.ValueType = PivotGridValueType.Value Then
'            If e.Field.AreaIndex = PivotArea.RowArea Then
'                If e.MaxIndex = e.MinIndex Then
'                    e.DisplayText = e.Value.ToString() & " Average"
'                Else
'                    e.DisplayText = e.Value.ToString()
'                End If
'            End If
'        End If
'    End If
'End If
'End If
'End If
'End If
'End If
'End Sub

'#Region "AspxPivotGrid Export Events"

'Protected Sub btnAspxPivotGridExport_Click(sender As Object, e As EventArgs)
'    ExportPivot(True)
'End Sub

'#End Region

'End Class

''Protected Sub ASPxTreeList1_HtmlDataCellPrepared(ByVal sender As Object, ByVal e As TreeListHtmlDataCellEventArgs)
''    Dim tooltip As Object = e.GetValue("Tooltip")
''    If tooltip IsNot Nothing Then
''        e.Cell.Attributes.Add("title", tooltip.ToString())
''    End If
''End Sub

''Protected Sub resetUBRsSession_Callback(source As Object, e As CallbackEventArgs)
''End Sub

''End Class

