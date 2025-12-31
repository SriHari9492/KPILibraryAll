Imports System.Configuration
Imports System.Data.SqlClient
Imports System.Reflection
Imports DevExpress.DataProcessing
Imports DevExpress.Web
Imports DevExpress.Web.ASPxGridView
Imports DevExpress.Web.ASPxPivotGrid
Imports DevExpress.Web.Internal.XmlProcessor
Imports DevExpress.XtraPivotGrid
Imports DevExpress.XtraRichEdit.Export.Doc
Imports DevExpress.XtraRichEdit.Import.Doc
Imports DocumentFormat.OpenXml.Spreadsheet
Public Class Stake1
    Inherits System.Web.UI.Page


    Private ReadOnly Property ConnStr As String
        Get
            Return ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString
        End Get
    End Property

    Private Property CurrentSection As String
        Get
            Dim v = TryCast(ViewState("CurrentSection"), String)
            If v Is Nothing Then Return String.Empty
            Return v
        End Get
        Set(value As String)
            ViewState("CurrentSection") = value
        End Set
    End Property
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Not IsPostBack Then


            Session("KPIReportData") = Nothing
            LoadKPIReport()
            SelectedKPIName = String.Empty
            SelectedKPIID = String.Empty

            ' Load dropdown options
            BindKPIDropdowns()

            ' Load grid data
            BindAllData()
        End If

    End Sub

    Protected Sub btnSearch_Click(ByVal sender As Object, ByVal e As EventArgs)
        LoadKPIReport()
    End Sub

    Private Sub LoadKPIReport()
        Try
            Dim query As String = "SELECT KPI_ID, KPI_Name FROM KPIs WHERE 1=1"
            If Not String.IsNullOrEmpty(txtSearch.Text) Then
                query += " AND KPI_Name LIKE @SearchTerm"
            End If
            query += " ORDER BY KPI_ID"

            Using conn As New SqlConnection("MyDbConnection")
                Using cmd As New SqlCommand(query, conn)
                    If Not String.IsNullOrEmpty(txtSearch.Text) Then
                        cmd.Parameters.AddWithValue("@SearchTerm", "%" & txtSearch.Text & "%")
                    End If
                    Dim adapter As New SqlDataAdapter(cmd)
                    Dim ds As New DataSet()
                    adapter.Fill(ds, "KPIs")
                    Session("KPIReportData") = ds
                    gvKPI.DataSource = ds.Tables("KPIs")
                    gvKPI.DataBind()
                End Using
            End Using
        Catch ex As Exception
            lblError.Text = "Error loading data: " & ex.Message
            lblError.Visible = True
        End Try
    End Sub

    Protected Sub gvKPI_DataBinding(ByVal sender As Object, ByVal e As EventArgs)
        If Session("KPIReportData") IsNot Nothing Then
            Dim ds As DataSet = CType(Session("KPIReportData"), DataSet)
            gvKPI.DataSource = ds.Tables("KPIs")
        End If
    End Sub

    ' Export Handlers
    Protected Sub ExportToPDF()
        ExportReport("pdf")
    End Sub

    Protected Sub ExportToExcel()
        ExportReport("excel")
    End Sub

    Protected Sub ExportToWord()
        ExportReport("word")
    End Sub

    Private Sub ExportReport(exportType As String)
        Try
            If Session("KPIReportData") Is Nothing Then
                lblError.Text = "No data to export."
                lblError.Visible = True
                Return
            End If

            Dim ds As DataSet = CType(Session("KPIReportData"), DataSet)
            Dim report As New ReportDocument()
            report.Load(Server.MapPath("~/Reports/KPIReport.rpt")) ' Create this .rpt file with KPI layout
            report.SetDataSource(ds)

            Dim stream As New System.IO.MemoryStream()
            Select Case exportType.ToLower()
                Case "pdf"
                    report.ExportToStream(ExportFormatType.PortableDocFormat, stream)
                    Response.ContentType = "application/pdf"
                    Response.AddHeader("Content-Disposition", "attachment;filename=KPIReport.pdf")
                Case "excel"
                    ' Use DevExpress for Excel export from grid
                    Dim exporter As New ASPxGridViewExporter()
                    exporter.GridViewID = gvKPI.ID
                    exporter.WriteXlsToResponse("KPIReport.xls", True)
                    Return ' Direct response, no stream
                Case "word"
                    report.ExportToStream(ExportFormatType.WordForWindows, stream)
                    Response.ContentType = "application/msword"
                    Response.AddHeader("Content-Disposition", "attachment;filename=KPIReport.doc")
            End Select

            Response.BinaryWrite(stream.ToArray())
            Response.End()
            report.Close()
            report.Dispose()
        Catch ex As Exception
            lblError.Text = "Export failed: " & ex.Message
            lblError.Visible = True
        End Try
    End Sub

    Protected Overrides Sub Finalize()
        MyBase.Finalize()
        If Session("KPIReportData") IsNot Nothing Then
            Session.Remove("KPIReportData")
        End If
    End Sub
    Private Function GetKPIIDList() As List(Of DropdownItem)
        Dim items As New List(Of DropdownItem)()
        Dim connStr As String = ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString

        Using conn As New SqlConnection(connStr)
            Using cmd As New SqlCommand("SELECT DISTINCT [KPI ID] FROM KPITable", conn)
                conn.Open()
                Using reader As SqlDataReader = cmd.ExecuteReader()
                    While reader.Read()
                        items.Add(New DropdownItem With {
                        .ID = reader("KPI ID").ToString(),
                        .Name = reader("KPI ID").ToString()
                    })
                    End While
                End Using
            End Using
        End Using

        ' Optional: Add "All" option
        items.Insert(0, New DropdownItem With {.ID = "EMS_All", .Name = "-- All KPI IDs --"})

        Return items
    End Function
    Public Class DropdownItem
        Public Property ID As String
        Public Property Name As String
    End Class

    Private Sub BindKPINames()
        cbKPIName.Items.Clear()
        cbKPIName.Items.Add("-- All KPIs --", "")
        Using cn As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand("SELECT [KPI ID] AS KPI_ID, [KPI Name] AS KPI_Name FROM [dbo].[KPITable] WHERE [KPI Name] IS NOT NULL ORDER BY [KPI Name]", cn)
                cn.Open()
                Using rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        Dim kpiId = rdr("KPI_ID").ToString()
                        Dim kpiName = rdr("KPI_Name").ToString()
                        cbKPIName.Items.Add(kpiName, kpiId)
                    End While
                End Using
            End Using
        End Using
        cbKPIName.SelectedIndex = 0
    End Sub




    Private Property SelectedKPIName As String
        Get
            Return If(ViewState("SelectedKPIName") Is Nothing, String.Empty, ViewState("SelectedKPIName").ToString())
        End Get
        Set(value As String)
            ViewState("SelectedKPIName") = value
        End Set
    End Property

    Private Property SelectedKPIID As String
        Get
            Return If(ViewState("SelectedKPIID") Is Nothing, String.Empty, ViewState("SelectedKPIID").ToString())
        End Get
        Set(value As String)
            ViewState("SelectedKPIID") = value
        End Set
    End Property


    Private Sub BindKPIDropdowns()
        Dim dt = GetKpiData(SelectedKPIName, SelectedKPIID) ' Get all KPIs
        ' Get all KPIs

        ' Bind KPI Name ComboBox
        cbKPIName.DataSource = dt
        cbKPIName.TextField = "KPI Name"  ' ✅ Correct - matches the actual column name
        cbKPIName.ValueField = "KPI ID"   ' ✅ Correct

        cbKPIName.DataBind()
        cbKPIName.Items.Insert(0, New ListEditItem("-- All KPIs --", ""))

        ' Bind KPI ID ComboBox
        cbKPIID.DataSource = dt
        cbKPIID.TextField = "KPI ID"
        cbKPIID.ValueField = "KPI ID"
        cbKPIID.DataBind()
        cbKPIID.Items.Insert(0, New ListEditItem("-- All KPI IDs --", ""))
    End Sub


    Protected Sub ddlSection_Init(sender As Object, e As EventArgs)

    End Sub

    Private Sub BindAllData()
        Dim dt = GetKpiData(SelectedKPIName, SelectedKPIID)
        gvKPI.DataSource = dt
        gvKPI.DataBind()
        pvKPI.DataSource = dt
        pvKPI.DataBind()

    End Sub

    Private Function GetKpiData(kpiNameFilter As String, kpiIdFilter As String) As DataTable
        Dim sql As String =
        "SELECT [ID], [KPI ID], [KPI or Standalone Metric], [KPI Name], [KPI Short Description], " &
        "[KPI Impact], [Numerator Description], [Denominator Description], [Unit], [Datasource], " &
        "[OrderWithinSecton], [Active], [FLAG_DIVISINAL], [Flag_Vendor], [Flag_EngagementID], " &
        "[Flag_ContractID], [FLAG_COSTCENTRE], [FLAG_DEUBALvl4], [Flag_HRID], [FLAG_REQUESTID], [KPI_Section] " &
        "FROM [dbo].[KPITable] " &
        "WHERE (@name = '' OR [KPI Name] = @name) " &
        "AND (@id = '' OR [KPI ID] = @id) " &
        "ORDER BY [KPI_Section], [KPI Name]"



        Dim dt As New DataTable()
        Using cn As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand(sql, cn)
                cmd.Parameters.Add("@name", SqlDbType.VarChar, 100).Value = If(String.IsNullOrEmpty(kpiNameFilter), String.Empty, kpiNameFilter)
                cmd.Parameters.Add("@id", SqlDbType.VarChar, 100).Value = If(String.IsNullOrEmpty(kpiIdFilter), String.Empty, kpiIdFilter)
                Using da As New SqlDataAdapter(cmd)
                    da.Fill(dt)
                End Using
            End Using
        End Using

        ' Add calculated columns for Y and N
        dt.Columns.Add("IsY", GetType(Integer))
        dt.Columns.Add("IsN", GetType(Integer))

        For Each row As DataRow In dt.Rows
            Dim active As String = row("Active").ToString().Trim().ToUpperInvariant()
            row("IsY") = If(active = "Y" OrElse active = "YES" OrElse active = "1", 1, 0)
            row("IsN") = If(active = "N" OrElse active = "NO" OrElse active = "0", 1, 0)
        Next
        Return dt
    End Function




    Protected Sub cpMain_Callback(sender As Object, e As CallbackEventArgsBase)
        Select Case e.Parameter
            Case "apply"

                SelectedKPIName = If(cbKPIName.Value Is Nothing, String.Empty, cbKPIName.Value.ToString())
                SelectedKPIID = If(cbKPIID.Value Is Nothing, String.Empty, cbKPIID.Value.ToString())

                BindAllData()

            Case "exportgrid"
                If gvKPI.DataSource Is Nothing Then BindAllData()
                ExportGrid()

            Case "exportPivot"
                If pvKPI.DataSource Is Nothing Then BindAllData()
                ExportPivot()
        End Select
    End Sub


    'Private Sub ExportGrid()
    '    Try
    '        Dim t = gridExporter.GetType()
    '        Dim m = t.GetMethod("WriteXlsToResponse", New Type() {GetType(String)})
    '        If m IsNot Nothing Then
    '            m.Invoke(gridExporter, New Object() {"KPI_Grid_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".xlsx"})
    '            Return
    '        End If
    '        m = t.GetMethod("WriteXlsToResponse", New Type() {GetType(String)})
    '        If m IsNot Nothing Then
    '            m.Invoke(gridExporter, New Object() {"KPI_Grid_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".xls"})
    '            Return
    '        End If
    '        WriteDataTableAsCsvResponse(TryCast(gvKPI.DataSource, DataTable), "KPI_Grid_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".csv")
    '        WriteDataTableAsCsvResponse(TryCast(gvKPI.DataSource, DataTable), "KPI_Grid_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".csv")
    '    Catch
    '    End Try
    'End Sub

    'Private Sub ExportPivot()
    '    Try
    '        Dim t = pivotexporter.GetType()
    '        Dim m = t.GetMethod("WriteXlsToResponse", New Type() {GetType(String)})
    '        If m IsNot Nothing Then
    '            m.Invoke(pivotexporter, New Object() {"KPI_Pivot_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".xlsx"})
    '            Return
    '        End If
    '        m = t.GetMethod("WriteXlsToResponse", New Type() {GetType(String)})
    '        If m IsNot Nothing Then
    '            m.Invoke(pivotexporter, New Object() {"KPI_Pivot_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".xls"})
    '            Return
    '        End If
    '        WriteDataTableAsCsvResponse(TryCast(pvKPI.DataSource, DataTable), "KPI_Pivot_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".csv")
    '    Catch
    '        WriteDataTableAsCsvResponse(TryCast(pvKPI.DataSource, DataTable), "KPI_Pivot_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".csv")

    '    End Try
    'End Sub


    'Private Sub WriteDataTableAsCsvResponse(dt As DataTable, FileName As String)
    '    If dt Is Nothing Then dt = GetKpiData(SelectedKPIName, SelectedKPIID)
    '    Response.Clear()
    '    Response.ContentType = "text/csv"
    '    Response.AddHeader("Content-Disposition", "attachment;filename=" & FileName)
    '    For i As Integer = 0 To dt.Columns.Count - 1
    '        Response.Write("""" & dt.Columns(i).ColumnName.Replace("""", """""") & """")
    '        If i < dt.Columns.Count - 1 Then Response.Write(", ")
    '    Next
    '    Response.Write(vbCrLf)
    '    For Each r As DataRow In dt.Rows
    '        For i As Integer = 0 To dt.Columns.Count - 1
    '            Dim v As String = If(r(i) IsNot Nothing, r(i).ToString(), "")
    '            v = v.Replace("""", """""")
    '            Response.Write("""" & v & """")
    '            If i < dt.Columns.Count - 1 Then Response.Write(",")
    '        Next
    '        Response.Write(vbCrLf)
    '    Next
    '    Response.End()
    'End Sub




    Private Sub ExportGrid()
        Try
            gridExporter.WriteXlsxToResponse("KPI_Grid_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".xlsx")

        Catch ex As Exception
            WriteDataTableAsCsvResponse(TryCast(gvKPI.DataSource, DataTable), "KPI_Grid_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".csv")
        End Try
    End Sub

    Private Sub ExportPivot()
        Try
            Dim t = pivotexporter.GetType()
            Dim m = t.GetMethod("WriteXlsToResponse", New Type() {GetType(String)})
            If m IsNot Nothing Then
                m.Invoke(pivotexporter, New Object() {"KPI_Pivot_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".xls"})
                Return
            End If
            ' Fallback to CSV
            WriteDataTableAsCsvResponse(TryCast(pvKPI.DataSource, DataTable), "KPI_Pivot_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".csv")
        Catch ex As Exception
            WriteDataTableAsCsvResponse(TryCast(pvKPI.DataSource, DataTable), "KPI_Pivot_" & DateTime.Now.ToString("yyyyMMdd_HHmm") & ".csv")
        End Try
    End Sub

    Private Sub WriteDataTableAsCsvResponse(dt As DataTable, FileName As String)
        If dt Is Nothing Then dt = GetKpiData(SelectedKPIName, SelectedKPIID)
        Response.Clear()
        Response.ContentType = "text/csv"
        Response.AddHeader("Content-Disposition", "attachment;filename=" & FileName)

        ' Write header
        For i As Integer = 0 To dt.Columns.Count - 1
            Response.Write("""" & dt.Columns(i).ColumnName.Replace("""", """""") & """")
            If i < dt.Columns.Count - 1 Then Response.Write(",")
        Next
        Response.Write(vbCrLf)

        ' Write data
        For Each r As DataRow In dt.Rows
            For i As Integer = 0 To dt.Columns.Count - 1
                Dim v As String = If(r(i) IsNot Nothing, r(i).ToString(), "")
                v = v.Replace("""", """""")
                Response.Write("""" & v & """")
                If i < dt.Columns.Count - 1 Then Response.Write(",")
            Next
            Response.Write(vbCrLf)
        Next

        ' ✅ Safe way to end response
        Response.Flush()
        Response.Close()
    End Sub




    Protected Sub gvKPI_HtmlDataCellPrepared(sender As Object, e As ASPxGridViewTableDataCellEventArgs)
        If String.Equals(e.DataColumn.FieldName, "Active", StringComparison.OrdinalIgnoreCase) Then
            Dim val = If(e.CellValue, "").ToString().Trim().ToLowerInvariant()
            If val = "no" OrElse val = "false" OrElse val = "0" Then
                e.Cell.BackColor = System.Drawing.Color.MistyRose
            ElseIf val = "yes" OrElse val = "true" OrElse val = "1" Then
                e.Cell.BackColor = System.Drawing.Color.Honeydew
            End If
        End If
    End Sub




    Protected Sub pvKPI_CellClick(sender As Object, e As EventArgs)
        Try
            Dim pivot = TryCast(sender, DevExpress.Web.ASPxPivotGrid.ASPxPivotGrid)
            If pivot IsNot Nothing Then
                ' use reflection to call e.CreateDrillDownDataSource()
                Dim m = e.GetType().GetMethod("CreateDrillDownDataSource")
                If m IsNot Nothing Then
                    Dim ds = m.Invoke(e, Nothing)
                    gvDrill.DataSource = ds
                    gvDrill.DataBind()
                    popupDrillDown.ShowOnPageLoad = True
                    Return
                End If
            End If

            ' fallback if reflection fails
            gvDrill.DataSource = GetKpiData(SelectedKPIName, SelectedKPIID)
            gvDrill.DataBind()
            popupDrillDown.ShowOnPageLoad = True
        Catch
            gvDrill.DataSource = GetKpiData(SelectedKPIName, SelectedKPIID)
            gvDrill.DataBind()
            popupDrillDown.ShowOnPageLoad = True
        End Try
    End Sub


    ' Ensures the header filter popup opens with all items checked (Select All effect)
    Protected Sub pvKPI_CustomFilterPopupItems(sender As Object, e As DevExpress.Web.ASPxPivotGrid.PivotCustomFilterPopupItemsEventArgs) Handles pvKPI.CustomFilterPopupItems
        e.CheckAllItems(True)
    End Sub

End Class
