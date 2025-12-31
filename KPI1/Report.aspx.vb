
Imports System.Collections
Imports System.Collections.Generic
Imports System.ComponentModel
Imports System.Data
Imports System.Data.Common
Imports System.Data.Linq
Imports System.Data.SqlClient
Imports System.Diagnostics
Imports System.Threading.Tasks
Imports System.Web.UI.HtmlControls
Imports System.Web.UI.WebControls
Imports ADUVO.UTILITIES
Imports DEV.FReport
Imports DevExpress.Data.PivotGrid
Imports DevExpress.PivotGrid.SliceQueryEngine
Imports DevExpress.Web
Imports DevExpress.Web.ASPxGridView
Imports DevExpress.Web.ASPxHtmlEditor
Imports DevExpress.Web.ASPxPivotGrid
Imports DevExpress.Web.ASPxTreeList
Imports DevExpress.Web.Data
Imports DevExpress.Web.Internal
Imports DevExpress.XtraPivotGrid
Imports Microsoft.SqlServer
Imports System.Configuration
Imports System.IO
Imports System.Web.Script.Services
Imports System.Web.Services
Public Class Report
    Inherits System.Web.UI.Page


    Private _selectedKPIID As String = ""

    Protected Sub Page_Init(sender As Object, e As EventArgs) Handles Me.Init
        If Not IsPostBack Then
            LoadKPIDropdown()
        End If
    End Sub

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        ' Leave empty or add custom logic if needed
    End Sub

    ''' <summary>
    ''' Loads KPI dropdown from KPITable
    ''' </summary>
    Private Sub LoadKPIDropdown()
        Dim sql As String = "SELECT [KPI ID] AS KPI_ID, [KPI Name] AS KPI_Name FROM KPITable ORDER BY [KPI Name]"
        Using cn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
            Using da As New SqlDataAdapter(sql, cn)
                Dim dt As New DataTable()
                da.Fill(dt)
                cbKPIFilter.DataSource = dt
                cbKPIFilter.DataBind()
            End Using
        End Using
        ' Add "All KPIs" placeholder
        cbKPIFilter.Items.Insert(0, New ListEditItem("-- All KPIs --", ""))
    End Sub

    ''' <summary>
    ''' Event when KPI dropdown selection changes (not used directly due to callbacks)
    ''' </summary>
    Protected Sub cbKPIFilter_SelectedIndexChanged(sender As Object, e As EventArgs)
        _selectedKPIID = If(cbKPIFilter.Value, "").ToString()
    End Sub

    ''' <summary>
    ''' Loads grid data with optional KPI filter
    ''' </summary>
    ''' 

    Private Function GetDataSet(query As String) As DataSet
        Dim ds As New DataSet()
        Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
            Using da As New SqlDataAdapter(query, conn)
                da.Fill(ds)
            End Using
        End Using
        Return ds
    End Function
    Private Sub LoadGridViewData(gridView As ASPxGridView, externalFilters As String)
        ' ←←← REPLACE THIS WITH YOUR ACTUAL QUERY LOGIC FROM FReport.aspx.vb
        Dim baseQuery As String = "SELECT * FROM KPITable" ' ⚠️ CHANGE THIS!

        ' Apply KPI filter if selected
        If Not String.IsNullOrEmpty(_selectedKPIID) Then
            ' ⚠️ Ensure your report table has a column that matches KPI ID (e.g., "KPI_ID")
            baseQuery = $"SELECT * FROM ({baseQuery}) AS ReportData WHERE [KPI_ID] = N'{_selectedKPIID}'"
        End If

        '' Execute query using your existing helper
        'Dim ds As DataSet = DataManager.GetDataSet(baseQuery) ' ✅ Use DataManager, not DataHelper

        ''Dim oversizeReportRequests = DataManager.GetDBValue("SELECT [Value] FROM WebApp.Settings WHERE [Key] = 'OverSizeReportRequests'")

        '' Bind to grid
        'gridView.DataSource = ds
        '    gridView.DataBind()     YourMainReportTable
    End Sub

    ''' <summary>
    ''' Handles grid callback (e.g., when user clicks "Grid View")
    ''' </summary>
    Protected Sub GridViewEditor_CustomCallback(sender As Object, e As ASPxGridViewCustomCallbackEventArgs)
        Dim callbackParams As String() = ExtractCallbackParameters(e.Parameters)
        Dim externalFilters As String = String.Join("|", GetExternalFilterCallbackParameters(callbackParams))

        ' Extract KPI_ID from callback params
        _selectedKPIID = ""
        For Each param In callbackParams
            If param.StartsWith("KPI_ID:") Then
                _selectedKPIID = param.Substring("KPI_ID:".Length)
                Exit For
            End If
        Next

        ' LoadGridViewData(GridViewEditor, externalFilters)
    End Sub

    ' ───────────────────────────────────────────────
    '   REQUIRED HELPER METHODS (COPY FROM FReport.aspx.vb)
    ' ───────────────────────────────────────────────

    ''' <summary>
    ''' Splits callback parameters (e.g., "EXTERNALFILTERS|Location:NY|Status:Active")
    ''' </summary>
    Private Function ExtractCallbackParameters(parameters As String) As String()
        If String.IsNullOrEmpty(parameters) Then Return {}
        Return parameters.Split("|"c)
    End Function

    ''' <summary>
    ''' Extracts only the external filter part (after "EXTERNALFILTERS")
    ''' </summary>
    Private Function GetExternalFilterCallbackParameters(callbackParams As String()) As String()
        Dim filters As New List(Of String)
        Dim foundExternal As Boolean = False
        For Each param In callbackParams
            If param = "EXTERNALFILTERS" Then
                foundExternal = True
            ElseIf foundExternal AndAlso Not param.StartsWith("KPI_ID:") Then
                filters.Add(param)
            End If
        Next
        Return filters.ToArray()
    End Function

    ''' <summary>
    ''' Report type enum (copy from FReport.aspx.vb)
    ''' </summary>
    Public Enum ReportType
        Pivot = 1
        Grid = 2
    End Enum



    ' Protected Sub GridViewEditor_DataBound(sender As Object, e As EventArgs) Handles GridViewEditor.DataBound
    ' Add any post-binding logic here (e.g., save session, apply ragging)
    ' Copy from FReport.aspx.vb if you use it
    'End Sub

End Class

'Private _selectedKPIID As String = ""

'Protected Sub Page_Init(sender As Object, e As EventArgs) Handles Me.Init
'    If Not IsPostBack Then
'        LoadKPIDropdown()
'    End If
'End Sub

'Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

'End Sub



'Private Sub LoadKPIDropdown()
'    Dim sql As String = "SELECT [KPI ID] AS KPI_ID, [KPI Name] AS KPI_Name FROM KPITable ORDER BY [KPI Name]"
'    Using cn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
'        Using da As New SqlDataAdapter(sql, cn)
'            Dim dt As New DataTable()
'            da.Fill(dt)
'            cbKPIFilter.DataSource = dt
'            cbKPIFilter.DataBind()
'        End Using
'    End Using
'    ' Add "All KPIs" option
'    cbKPIFilter.Items.Insert(0, New ListEditItem("-- All KPIs --", ""))
'End Sub

'Protected Sub cbKPIFilter_SelectedIndexChanged(sender As Object, e As EventArgs)
'    ' Store the selected KPI ID in a class-level variable.
'    _selectedKPIID = cbKPIFilter.Value.ToString()
'    ' You can also store it in ViewState if needed for postbacks.
'    ' ViewState("SelectedKPIID") = _selectedKPIID
'End Sub


'Private Sub LoadGridViewData(gridView As ASPxGridView, externalFilters As String)
'    ' Build the base query (your existing logic)
'    Dim reportsSQL As String = BuildPivotViewQuery(externalFilters, ReportType.Grid)

'    ' Apply KPI filter if a KPI is selected
'    If Not String.IsNullOrEmpty(_selectedKPIID) Then
'        ' We assume your main report table has a column named "KPI_ID" that links to KPITable.
'        ' If your table doesn't have this column, you'll need to join it.
'        reportsSQL = $"SELECT * FROM ({reportsSQL}) AS ReportData WHERE [KPI_ID] = '{_selectedKPIID}'"
'    End If

'    ' Execute and bind
'    'Dim reportData As DataSet = DataHelper.GetDataSet(reportsSQL)

'    gridView.Columns.Clear()
'    gridView.AutoGenerateColumns = True
'    gridView.KeyFieldName = String.Empty
'    gridView.DataSource = reportData
'    gridView.DataBind()
'End Sub

'Protected Sub GridViewEditor_CustomCallback(sender As Object, e As ASPxGridViewCustomCallbackEventArgs)
'    Dim gv As ASPxGridView = CType(sender, ASPxGridView)
'    Dim callbackParameters() As String = ExtractCallbackParameters(e.Parameters)
'    Dim externalFilters() As String = GetExternalFilterCallbackParameters(callbackParameters)

'    ' Check for KPI_ID in parameters (if passed from client-side)
'    For Each param In callbackParameters
'        If param.StartsWith("KPI_ID:") Then
'            _selectedKPIID = param.Substring("KPI_ID:".Length)
'            Exit For
'        End If
'    Next

'    ' Load data with filters
'    LoadGridViewData(gv, externalFilters)
'End Sub

'Protected Sub aspxPivotGrid_CustomCallback(sender As Object, e As ASPxPivotGridCustomCallbackEventArgs)
'    ' Similar logic for Pivot Grid if required.
'    ' For now, we'll focus on the GridView.
'End Sub

'' --- Placeholder for your existing methods ---
'' You will need to copy the following methods from your FReport.aspx.vb file:
'' - BuildPivotViewQuery
'' - ExtractCallbackParameters
'' - GetExternalFilterCallbackParameters
'' - GridViewEditor_DataBound
'' - GridViewEditor_BeforeGetCallbackResult
'' - etc.

'' Since you requested a fresh page, I'm providing only the core logic for the KPI filter.
'' You must integrate the rest of your `FReport.aspx.vb` logic here.

'' --- Example placeholder for BuildPivotViewQuery (You need to implement this based on your schema) ---
'Private Function BuildPivotViewQuery(externalFilters As String, reportType As ReportType) As String
'    ' This is a placeholder. Replace with your actual logic.
'    ' For example, if you have a stored procedure or dynamic SQL.
'    Return "SELECT * FROM KPITable"
'End Function

'' --- Example placeholder for other required methods ---
'Private Function ExtractCallbackParameters(parameters As String) As String()
'    ' Implement based on your existing code.
'    Return New String() {}
'End Function

'Private Function GetExternalFilterCallbackParameters(callbackParameters As String()) As String()
'    ' Implement based on your existing code.
'    Return New String() {}
'End Function

'' --- Other required methods (copy from FReport.aspx.vb) ---
'' You must add these methods to make the page functional:
'' - GridViewEditor_DataBound
'' - GridViewEditor_BeforeGetCallbackResult
'' - GridViewEditor_CustomGetColumnData
'' - GridViewEditor_HtmlDataCellPrepared
'' - GridViewEditor_CellEditorInitialize
'' - aspxPivotGrid_CustomJSProperties
'' - aspxPivotGrid_FieldValueDisplayText
'' - BeginAspxGridViewCallback
'' - BeginAspxPivotGridCallback
'' - SetUBRATWhichDataIsViewed
'' - etc.


'End Class