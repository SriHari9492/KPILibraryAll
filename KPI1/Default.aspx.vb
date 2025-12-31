Imports System.Data.SqlClient
Imports System.IO
Imports System.Web.Script.Services
Imports System.Web.Services

Public Class _Default

    Inherits Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As EventArgs) Handles Me.Load

        If Not IsPostBack Then

            chkShowActive.Checked = True
            SqlDataSource1.SelectParameters("Status").DefaultValue = "Y"
            toggleLabel.InnerText = "Active:"
            SortColumn = "KPI or Standalone Metric"
            SortDirection = "ASC"
            SqlDataSource1.SelectParameters("SortColumn").DefaultValue = SortColumn
            SqlDataSource1.SelectParameters("SortDirection").DefaultValue = SortDirection
            GridView1.DataBind()
        End If
    End Sub


    Private Property SortColumn As String
        Get
            Return If(ViewState("SortColumn"), "KPI or Standalone Metric")
        End Get
        Set(value As String)
            ViewState("SortColumn") = value
        End Set
    End Property

    Private Property SortDirection As String
        Get
            Return If(ViewState("SortDirection"), "ASC")
        End Get
        Set(value As String)
            ViewState("SortDirection") = value
        End Set
    End Property

    Protected Sub chkShowActive_CheckedChanged(sender As Object, e As EventArgs)
        If chkShowActive.Checked Then
            SqlDataSource1.SelectParameters("Status").DefaultValue = "Y"
            toggleLabel.InnerText = "Active KPI's:"
        Else
            SqlDataSource1.SelectParameters("Status").DefaultValue = "N"
            toggleLabel.InnerText = "Inactive KPI's:"
        End If
        GridView1.DataBind()
    End Sub

    Protected Sub btnSubmit_Click(sender As Object, e As EventArgs) Handles btnSubmit.Click
        Dim originalKPIID As String = hfKPIID.Value.Trim()
        Dim orderValue As Integer = 0
        Dim valid As Boolean = True

        ' Clean and normalize inputs
        Dim kpiID As String = CleanInput(txtKPIID.Text)
        Dim metric As String = CleanInput(txtMetric.Text)
        Dim kpiName As String = CleanInput(txtKPIName.Text)
        Dim shortDesc As String = CleanInput(txtShortDesc.Text)
        Dim impact As String = CleanInput(txtImpact.Text)
        Dim numerator As String = CleanInput(txtNumerator.Text)
        Dim denom As String = CleanInput(txtDenom.Text)
        Dim unit As String = CleanInput(txtUnit.Text)
        Dim datasource As String = CleanInput(txtDatasource.Text)
        Dim orderText As String = CleanInput(txtOrder.Text)
        Dim section As String = CleanInput(txtSection.Text)
        Dim Constraints As String = CleanInput(txtConstraints.Text)
        Dim Subject_ME_Email As String = CleanInput(txtSubject_ME_Email.Text)
        Dim objectiveSubjectiveValue As String = CleanInput(ddlObjectiveSubjective.SelectedValue)
        Dim commentsValue As String = CleanInput(txtComments.Text)
        Dim Frequency As String = CleanInput(ddlFrequency.SelectedValue) ' Not in UI currently
        Dim Data_delay_in_Reporting_Period As String = CleanInput(txtDatadelayinReportingPeriod.Text) ' Not in UI currently

        ' Reset all error labels
        lblKPIError.Visible = False
        lblOrderError.Text = ""
        lblOrderError.Style("display") = "none"
        lblDuplicateMetricKPIError.Visible = False

        ' Basic field validation
        If String.IsNullOrWhiteSpace(kpiID) OrElse String.IsNullOrWhiteSpace(metric) OrElse
           String.IsNullOrWhiteSpace(kpiName) OrElse String.IsNullOrWhiteSpace(shortDesc) OrElse
           String.IsNullOrWhiteSpace(impact) OrElse String.IsNullOrWhiteSpace(numerator) OrElse
           String.IsNullOrWhiteSpace(denom) OrElse String.IsNullOrWhiteSpace(unit) OrElse
           String.IsNullOrWhiteSpace(datasource) OrElse String.IsNullOrWhiteSpace(orderText) OrElse
           String.IsNullOrWhiteSpace(Data_delay_in_Reporting_Period) Then
            'String.IsNullOrWhiteSpace(Frequency) OrElse

            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal_" & Guid.NewGuid().ToString(), "showPopup();", True)
            Return
        End If

        ' Order Validation
        If Not Integer.TryParse(orderText, orderValue) OrElse orderValue < 1 OrElse orderValue > 999 Then
            lblOrderError.Text = "Order must be between 1 and 999."
            lblOrderError.Visible = True
            valid = False
        End If

        'Else
        '    ' Check for duplicate order within same metric
        '    Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
        '        conn.Open()
        '        Using cmd As New SqlCommand("
        '            SELECT COUNT(*) FROM KPITable 
        '            WHERE [KPI or Standalone Metric] = @Metric 
        '              AND OrderWithinSecton = @Order 
        '              AND [KPI ID] <> @OriginalKPIID", conn)
        '            cmd.Parameters.AddWithValue("@Metric", metric)
        '            cmd.Parameters.AddWithValue("@Order", orderValue)
        '            cmd.Parameters.AddWithValue("@OriginalKPIID", originalKPIID)
        '            Dim count = Convert.ToInt32(cmd.ExecuteScalar())
        '            If count > 0 Then
        '                lblOrderError.Text = "No duplicate order allowed for same metric."
        '                lblOrderError.Visible = True
        '                valid = False
        '            End If
        '        End Using
        '    End Using
        'End If

        ' KPI ID uniqueness validation (if new or modified)
        If hfIsEdit.Value <> "true" OrElse kpiID <> originalKPIID Then
            Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
                conn.Open()
                Using cmd As New SqlCommand("SELECT COUNT(*) FROM KPITable WHERE [KPI ID] = @KPI_ID", conn)
                    cmd.Parameters.AddWithValue("@KPI_ID", kpiID)
                    Dim count = Convert.ToInt32(cmd.ExecuteScalar())
                    If count > 0 Then
                        lblKPIError.Visible = True
                        lblKPIError.Text = "KPI ID already exists"
                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowKPIError_" & Guid.NewGuid().ToString(),
                            "showKPIError('KPI ID already exists');", True)
                        System.Diagnostics.Debug.WriteLine("KPI ID validation failed: " & kpiID)
                        valid = False
                    End If
                End Using
            End Using
        End If

        ' KPI Name uniqueness per metric
        'Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
        '    conn.Open()
        '    Using cmd As New SqlCommand("
        '        SELECT COUNT(*) FROM KPITable 
        '        WHERE [KPI or Standalone Metric] = @Metric 
        '          AND [KPI Name] = @KPIName 
        '          AND [KPI ID] <> @OriginalKPIID", conn)
        '        cmd.Parameters.AddWithValue("@Metric", metric)
        '        cmd.Parameters.AddWithValue("@KPIName", kpiName)
        '        cmd.Parameters.AddWithValue("@OriginalKPIID", originalKPIID)
        '        Dim count = Convert.ToInt32(cmd.ExecuteScalar())
        '        If count > 0 Then
        '            lblDuplicateMetricKPIError.Text = "No duplicate names should be given to a single metric."
        '            lblDuplicateMetricKPIError.Visible = True
        '            valid = False
        '        End If
        '    End Using
        'End Using

        ' If validation failed, show modal and return
        If Not valid Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal_" & Guid.NewGuid().ToString(), "showPopup();", True)
            Return
        End If

        ' If we reach here, validation passed - proceed with save
        Try
            If hfIsEdit.Value = "true" Then
                ' Update existing record
                SqlDataSource1.UpdateParameters("OriginalKPIID").DefaultValue = originalKPIID
                SqlDataSource1.UpdateParameters("KPI_ID").DefaultValue = kpiID
                SqlDataSource1.UpdateParameters("KPI_or_Standalone_Metric").DefaultValue = metric
                SqlDataSource1.UpdateParameters("KPI_Name").DefaultValue = kpiName
                SqlDataSource1.UpdateParameters("KPI_Short_Description").DefaultValue = shortDesc
                SqlDataSource1.UpdateParameters("KPI_Impact").DefaultValue = impact
                SqlDataSource1.UpdateParameters("Numerator_Description").DefaultValue = numerator
                SqlDataSource1.UpdateParameters("Denominator_Description").DefaultValue = denom
                SqlDataSource1.UpdateParameters("Unit").DefaultValue = unit
                SqlDataSource1.UpdateParameters("Datasource").DefaultValue = datasource
                SqlDataSource1.UpdateParameters("OrderWithinSecton").DefaultValue = orderValue.ToString()
                SqlDataSource1.UpdateParameters("KPI_Section").DefaultValue = section
                SqlDataSource1.UpdateParameters("Constraints").DefaultValue = Constraints
                SqlDataSource1.UpdateParameters("Subject_ME_Email").DefaultValue = Subject_ME_Email
                SqlDataSource1.UpdateParameters("Objective_Subjective").DefaultValue = objectiveSubjectiveValue
                SqlDataSource1.UpdateParameters("Comments").DefaultValue = commentsValue
                SqlDataSource1.UpdateParameters("Frequency").DefaultValue = Frequency
                SqlDataSource1.UpdateParameters("Data_delay_in_Reporting_Period").DefaultValue = Data_delay_in_Reporting_Period
                SqlDataSource1.UpdateParameters("Active").DefaultValue = If(chkActive.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_DIVISINAL").DefaultValue = If(chkFlagDivisinal.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_VENDOR").DefaultValue = If(chkFlagVendor.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_ENGAGEMENTID").DefaultValue = If(chkFlagEngagement.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_CONTRACTID").DefaultValue = If(chkFlagContract.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_COSTCENTRE").DefaultValue = If(chkFlagCostcentre.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_DEUBALvl4").DefaultValue = If(chkFlagDeuballvl4.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_HRID").DefaultValue = If(chkFlagHRID.Checked, "Y", "N")
                SqlDataSource1.UpdateParameters("FLAG_REQUESTID").DefaultValue = If(chkFlagRequest.Checked, "Y", "N")
                SqlDataSource1.Update()
            Else
                ' Insert new record
                SqlDataSource1.InsertParameters("KPI_ID").DefaultValue = kpiID
                SqlDataSource1.InsertParameters("KPI_or_Standalone_Metric").DefaultValue = metric
                SqlDataSource1.InsertParameters("KPI_Name").DefaultValue = kpiName
                SqlDataSource1.InsertParameters("KPI_Short_Description").DefaultValue = shortDesc
                SqlDataSource1.InsertParameters("KPI_Impact").DefaultValue = impact
                SqlDataSource1.InsertParameters("Numerator_Description").DefaultValue = numerator
                SqlDataSource1.InsertParameters("Denominator_Description").DefaultValue = denom
                SqlDataSource1.InsertParameters("Unit").DefaultValue = unit
                SqlDataSource1.InsertParameters("Datasource").DefaultValue = datasource
                SqlDataSource1.InsertParameters("OrderWithinSecton").DefaultValue = orderValue.ToString()
                SqlDataSource1.InsertParameters("KPI_Section").DefaultValue = section
                SqlDataSource1.InsertParameters("Constraints").DefaultValue = Constraints
                SqlDataSource1.InsertParameters("Subject_ME_Email").DefaultValue = Subject_ME_Email
                SqlDataSource1.InsertParameters("Objective_Subjective").DefaultValue = objectiveSubjectiveValue
                SqlDataSource1.InsertParameters("Comments").DefaultValue = commentsValue
                SqlDataSource1.InsertParameters("Frequency").DefaultValue = Frequency
                SqlDataSource1.InsertParameters("Data_delay_in_Reporting_Period").DefaultValue = Data_delay_in_Reporting_Period
                SqlDataSource1.InsertParameters("Active").DefaultValue = If(chkActive.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_DIVISINAL").DefaultValue = If(chkFlagDivisinal.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_VENDOR").DefaultValue = If(chkFlagVendor.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_ENGAGEMENTID").DefaultValue = If(chkFlagEngagement.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_CONTRACTID").DefaultValue = If(chkFlagContract.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_COSTCENTRE").DefaultValue = If(chkFlagCostcentre.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_DEUBALvl4").DefaultValue = If(chkFlagDeuballvl4.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_HRID").DefaultValue = If(chkFlagHRID.Checked, "Y", "N")
                SqlDataSource1.InsertParameters("FLAG_REQUESTID").DefaultValue = If(chkFlagRequest.Checked, "Y", "N")
                SqlDataSource1.Insert()
            End If

            ' Success - clear form and refresh grid
            ClearForm()
            GridView1.DataBind()

            ' Hide modal and show success message
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "HideModal_" & Guid.NewGuid().ToString(),
                "hidePopup(); alert('KPI saved successfully!');", True)

        Catch ex As Exception
            ' Handle any database errors
            System.Diagnostics.Debug.WriteLine("Error saving KPI: " & ex.Message & " StackTrace: " & ex.StackTrace)
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModalError_" & Guid.NewGuid().ToString(),
                "showPopup(); alert('Error saving KPI: " & ex.Message.Replace("'", "\'") & "');", True)
        End Try
    End Sub

    Private Function CleanInput(text As String) As String
        If String.IsNullOrWhiteSpace(text) Then Return ""
        Return Regex.Replace(text.Trim(), "\s{2,}", " ")
    End Function

    Protected Sub GridView1_RowCommand(sender As Object, e As GridViewCommandEventArgs)
        If e.CommandName = "EditKPI" Then
            Dim index As Integer = Convert.ToInt32(e.CommandArgument)
            LoadEditData(index)
        ElseIf e.CommandName = "CustomSort" Then
            Dim args = e.CommandArgument.ToString().Split("|"c)
            If args.Length = 2 Then
                SortColumn = args(0)
                SortDirection = args(1)
                SqlDataSource1.SelectParameters("SortColumn").DefaultValue = SortColumn
                SqlDataSource1.SelectParameters("SortDirection").DefaultValue = SortDirection
                GridView1.DataBind()
            End If
        ElseIf e.CommandName = "CloneKPI" Then
            Dim index As Integer = Convert.ToInt32(e.CommandArgument)
            CloneKPI(index)



        End If
    End Sub



    Private Sub LoadEditData(rowIndex As Integer)
        Dim kpiId As String = GridView1.DataKeys(rowIndex).Value.ToString()


        hfIsEdit.Value = "true"
        hfKPIID.Value = kpiId
        lblFormTitle.Text = "Edit KPI"
        txtKPIID.Text = kpiId
        txtKPIID.Enabled = True

        Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
            conn.Open()
            Using cmd As New SqlCommand("SELECT * FROM KPITable WHERE [KPI ID] = @KPI_ID", conn)
                cmd.Parameters.AddWithValue("@KPI_ID", kpiId)
                Using reader As SqlDataReader = cmd.ExecuteReader()
                    If reader.Read() Then
                        txtMetric.Text = reader("KPI or Standalone Metric").ToString()
                        txtKPIName.Text = reader("KPI Name").ToString()
                        txtShortDesc.Text = reader("KPI Short Description").ToString()
                        txtImpact.Text = reader("KPI Impact").ToString()
                        txtNumerator.Text = reader("Numerator Description").ToString()
                        txtDenom.Text = reader("Denominator Description").ToString()
                        txtUnit.Text = reader("Unit").ToString()
                        txtDatasource.Text = reader("Datasource").ToString()
                        txtOrder.Text = reader("OrderWithinSecton").ToString()
                        txtSection.Text = reader("KPI_Section").ToString()
                        txtConstraints.Text = reader("Constraints").ToString()
                        txtSubject_ME_Email.Text = reader("Subject_ME_Email").ToString()
                        txtComments.Text = reader("Comments").ToString()
                        'ddlFrequency.SelectedValue = reader("Frequency").ToString()
                        txtDatadelayinReportingPeriod.Text = reader("Data_delay_in_Reporting_Period").ToString()
                        chkActive.Checked = reader("Active").ToString().ToUpper() = "Y"
                        chkFlagDivisinal.Checked = reader("FLAG_DIVISINAL").ToString().ToUpper() = "Y"
                        chkFlagVendor.Checked = reader("FLAG_VENDOR").ToString().ToUpper() = "Y"
                        chkFlagEngagement.Checked = reader("FLAG_ENGAGEMENTID").ToString().ToUpper() = "Y"
                        chkFlagContract.Checked = reader("FLAG_CONTRACTID").ToString().ToUpper() = "Y"
                        chkFlagCostcentre.Checked = reader("FLAG_COSTCENTRE").ToString().ToUpper() = "Y"
                        chkFlagDeuballvl4.Checked = reader("FLAG_DEUBALvl4").ToString().ToUpper() = "Y"
                        chkFlagHRID.Checked = reader("FLAG_HRID").ToString().ToUpper() = "Y"
                        chkFlagRequest.Checked = reader("FLAG_REQUESTID").ToString().ToUpper() = "Y"

                        Dim objSub As String = reader("Objective/Subjective").ToString()
                        If ddlObjectiveSubjective.Items.FindByValue(objSub) IsNot Nothing Then
                            ddlObjectiveSubjective.SelectedValue = objSub
                        Else
                            ddlObjectiveSubjective.SelectedValue = "" ' Fallback
                        End If


                        Dim Frequency As String = reader("Frequency").ToString()

                        If ddlFrequency.Items.FindByValue(Frequency) IsNot Nothing Then
                            ddlFrequency.SelectedValue = Frequency
                        Else
                            ddlFrequency.SelectedValue = " " ' Fallback to -- Select --
                        End If

                    End If
                End Using
            End Using
        End Using

        ' Hide error labels when loading edit data
        lblKPIError.Visible = False
        lblOrderError.Text = ""
        lblOrderError.Style("display") = "none"
        lblDuplicateMetricKPIError.Visible = False

        topSaveContainer.Visible = False
        hfShowBottomSubmit.Value = "true"


        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal_" & Guid.NewGuid().ToString(), "showPopup(); hideKPIError();", True)
    End Sub

    Private Sub ClearForm()
        hfIsEdit.Value = "false"
        hfKPIID.Value = ""
        lblFormTitle.Text = "Add KPI"
        txtMetric.Text = ""
        txtKPIName.Text = ""
        txtKPIID.Text = ""
        txtShortDesc.Text = ""
        txtImpact.Text = ""
        txtNumerator.Text = ""
        txtDenom.Text = ""
        txtUnit.Text = ""
        txtDatasource.Text = ""
        txtOrder.Text = ""
        txtSection.Text = ""
        txtConstraints.Text = ""
        txtSubject_ME_Email.Text = ""
        txtComments.Text = ""
        'ddlFrequency.Text = ""
        txtDatadelayinReportingPeriod.Text = ""
        txtKPIID.Enabled = True



        If ddlObjectiveSubjective.Items.Count > 0 Then
            ddlObjectiveSubjective.ClearSelection()
            If ddlObjectiveSubjective.Items.FindByValue("") IsNot Nothing Then
                ddlObjectiveSubjective.SelectedValue = ""
            Else
                ddlObjectiveSubjective.SelectedIndex = 0
            End If
        End If

        If ddlFrequency.Items.Count > 0 Then
            ddlFrequency.ClearSelection()
            If ddlFrequency.Items.FindByValue(" ") IsNot Nothing Then
                ddlFrequency.SelectedValue = " "
            Else
                ddlFrequency.SelectedIndex = 0
            End If
        End If

        topSaveContainer.Visible = False
        hfShowBottomSubmit.Value = "true"


        chkActive.Checked = False
        chkFlagDivisinal.Checked = False
        chkFlagVendor.Checked = False
        chkFlagEngagement.Checked = False
        chkFlagContract.Checked = False
        chkFlagCostcentre.Checked = False
        chkFlagDeuballvl4.Checked = False
        chkFlagHRID.Checked = False
        chkFlagRequest.Checked = False

        ' Hide all error labels
        lblKPIError.Visible = False
        lblOrderError.Text = ""
        lblOrderError.Style("display") = "none"
        lblDuplicateMetricKPIError.Visible = False
    End Sub

    Protected Sub btnAddKPI_Click(sender As Object, e As EventArgs)
        ClearForm()
        lblFormTitle.Text = "Add KPI"
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal_" & Guid.NewGuid().ToString(), "showPopup(); hideKPIError();", True)
    End Sub

    <WebMethod(EnableSession:=False)>
    <ScriptMethod(ResponseFormat:=ResponseFormat.Json)>
    Public Shared Function CheckKPIExists(kpiID As String) As Boolean
        Try
            ' Clean the input
            If String.IsNullOrWhiteSpace(kpiID) Then
                System.Diagnostics.Debug.WriteLine("CheckKPIExists: Empty or null KPI ID")
                Return False
            End If

            kpiID = kpiID.Trim()
            System.Diagnostics.Debug.WriteLine("CheckKPIExists: Checking KPI ID: " & kpiID)

            Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
                Using cmd As New SqlCommand("SELECT COUNT(*) FROM KPITable WHERE [KPI ID] = @KPI_ID", conn)
                    cmd.Parameters.AddWithValue("@KPI_ID", kpiID)
                    conn.Open()
                    Dim count As Integer = Convert.ToInt32(cmd.ExecuteScalar())
                    System.Diagnostics.Debug.WriteLine("CheckKPIExists: Result for " & kpiID & ": " & (count > 0))
                    Return count > 0
                End Using
            End Using
        Catch ex As Exception
            ' Log detailed error information
            System.Diagnostics.Debug.WriteLine("CheckKPIExists Error: " & ex.Message & " StackTrace: " & ex.StackTrace)
            Return False ' Allow server-side validation to handle
        End Try
    End Function


    Protected Sub GridView1_RowCreated(sender As Object, e As GridViewRowEventArgs) Handles GridView1.RowCreated
        If e.Row.RowType = DataControlRowType.Header Then
            For i As Integer = 0 To GridView1.Columns.Count - 1
                Dim tf = TryCast(GridView1.Columns(i), TemplateField)
                If tf IsNot Nothing AndAlso Not String.IsNullOrEmpty(tf.SortExpression) Then
                    System.Diagnostics.Debug.WriteLine("Column " & i & ": SortExpression = " & tf.SortExpression & ", Current SortColumn = " & SortColumn)
                    Dim cell = e.Row.Cells(i)
                    Dim lblSort As Label = Nothing
                    Select Case tf.SortExpression
                        Case "KPI or Standalone Metric"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortMetric"), Label)
                        Case "KPI Name"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortKPIName"), Label)
                        Case "KPI ID"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortKPIID"), Label)
                        Case "KPI Short Description"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortShortDesc"), Label)
                        Case "KPI Impact"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortImpact"), Label)
                        Case "Numerator Description"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortNum"), Label)
                        Case "Denominator Description"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortDen"), Label)
                        Case "Unit"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortUnit"), Label)
                        Case "Datasource"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortDS"), Label)
                        Case "OrderWithinSecton"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortOrder"), Label)
                        Case "KPI_Section"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortSection"), Label)
                        Case "Constraints"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortConstraints"), Label)
                        Case "Subject_ME_Email"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortSubject_ME_Email"), Label)
                        Case "Objective/Subjective"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortObjSub"), Label)
                        Case "Comments"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortComments"), Label)

                        Case "Frequency"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortFrequency"), Label)
                        Case "Data delay in Reporting Period"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortData_delay_in_Reporting_Period"), Label)

                        Case "Active"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortActive"), Label)
                        Case "FLAG_DIVISINAL"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortDiv"), Label)
                        Case "FLAG_VENDOR"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortVendor"), Label)
                        Case "FLAG_ENGAGEMENTID"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortEng"), Label)
                        Case "FLAG_CONTRACTID"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortContract"), Label)
                        Case "FLAG_COSTCENTRE"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortCC"), Label)
                        Case "FLAG_DEUBALvl4"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortLvl4"), Label)
                        Case "FLAG_HRID"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortHRID"), Label)
                        Case "FLAG_REQUESTID"
                            lblSort = TryCast(cell.FindControl("lblCurrentSortReq"), Label)

                    End Select
                    If lblSort IsNot Nothing AndAlso tf.SortExpression = SortColumn Then
                        lblSort.Text = If(SortDirection = "DESC", "▲", "▼")
                    ElseIf lblSort IsNot Nothing Then
                        lblSort.Text = ""
                    End If
                End If
            Next
        End If
    End Sub



    Private Sub CloneKPI(rowIndex As Integer)
        Dim kpiId As String = GridView1.DataKeys(rowIndex).Value.ToString()
        hfIsEdit.Value = "false" ' Mark that this is NOT an edit; it will be a new insert
        hfKPIID.Value = "" ' Clear any previous values
        lblFormTitle.Text = "Clone KPI"

        Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
            conn.Open()
            Using cmd As New SqlCommand("SELECT * FROM KPITable WHERE [KPI ID] = @KPI_ID", conn)
                cmd.Parameters.AddWithValue("@KPI_ID", kpiId)
                Using reader As SqlDataReader = cmd.ExecuteReader()
                    If reader.Read() Then
                        txtKPIID.Text = "" ' Clear, require new unique ID for the cloned KPI
                        txtKPIID.Enabled = True
                        txtMetric.Text = ""
                        txtKPIName.Text = reader("KPI Name").ToString()
                        txtShortDesc.Text = reader("KPI Short Description").ToString()
                        txtImpact.Text = reader("KPI Impact").ToString()
                        txtNumerator.Text = reader("Numerator Description").ToString()
                        txtDenom.Text = reader("Denominator Description").ToString()
                        txtUnit.Text = reader("Unit").ToString()
                        txtDatasource.Text = reader("Datasource").ToString()
                        txtOrder.Text = ""
                        txtConstraints.Text = reader("Constraints").ToString()
                        txtSubject_ME_Email.Text = reader("Subject_ME_Email").ToString()
                        txtComments.Text = reader("Comments").ToString()
                        'ddlFrequency.Text = reader("Frequency").ToString() 
                        txtDatadelayinReportingPeriod.Text = reader("Data_delay_in_Reporting_Period").ToString()
                        chkActive.Checked = reader("Active").ToString().ToUpper() = "Y"
                        chkFlagDivisinal.Checked = reader("FLAG_DIVISINAL").ToString().ToUpper() = "Y"
                        chkFlagVendor.Checked = reader("FLAG_VENDOR").ToString().ToUpper() = "Y"
                        chkFlagEngagement.Checked = reader("FLAG_ENGAGEMENTID").ToString().ToUpper() = "Y"
                        chkFlagContract.Checked = reader("FLAG_CONTRACTID").ToString().ToUpper() = "Y"
                        chkFlagCostcentre.Checked = reader("FLAG_COSTCENTRE").ToString().ToUpper() = "Y"
                        chkFlagDeuballvl4.Checked = reader("FLAG_DEUBALvl4").ToString().ToUpper() = "Y"
                        chkFlagHRID.Checked = reader("FLAG_HRID").ToString().ToUpper() = "Y"
                        chkFlagRequest.Checked = reader("FLAG_REQUESTID").ToString().ToUpper() = "Y"
                        Dim objSub As String = reader("Objective/Subjective").ToString()
                        If ddlObjectiveSubjective.Items.FindByValue(objSub) IsNot Nothing Then
                            ddlObjectiveSubjective.SelectedValue = objSub
                        Else
                            ddlObjectiveSubjective.SelectedValue = "" ' Fallback
                        End If

                        Dim Frequency As String = reader("Frequency").ToString()

                        If ddlFrequency.Items.FindByValue(Frequency) IsNot Nothing Then
                            ddlFrequency.SelectedValue = Frequency
                        Else
                            ddlFrequency.SelectedValue = " " ' Fallback to -- Select --
                        End If

                    End If
                End Using
            End Using
        End Using


        topSaveContainer.Visible = True
        hfShowBottomSubmit.Value = "false"
        lblFormTitle.Text = "Clone KPI
"
        lblKPIError.Visible = False
        lblOrderError.Text = ""
        lblOrderError.Style("display") = "none"
        lblDuplicateMetricKPIError.Visible = False

        ' Show modal for user to enter new KPI ID, make edit if needed, and submit
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModal", "showPopup(); checkRequiredCloneFields();", True)


    End Sub




    'Private Sub LoadCloneData(rowIndex As Integer)
    '    ' Validate row index
    '    If rowIndex < 0 Then
    '        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "InvalidRow", "alert('Invalid row index.');", True)
    '        Return
    '    End If

    '    If GridView1.DataKeys.Count = 0 OrElse rowIndex >= GridView1.DataKeys.Count Then
    '        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "NoData", "alert('No KPI data available.');", True)
    '        Return
    '    End If

    '    Dim originalKpiId As String = GridView1.DataKeys(rowIndex).Value?.ToString()
    '    If String.IsNullOrEmpty(originalKpiId) Then
    '        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "NoKPIID", "alert('KPI ID not found.');", True)
    '        Return
    '    End If

    '    Using conn As New SqlConnection(ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString)
    '        conn.Open()

    '        ' Query to find max "testX" suffix in KPI ID
    '        Dim query As String = "
    '        SELECT ISNULL(MAX(CAST(
    '            CASE 
    '                WHEN LOWER([KPI ID]) LIKE 'test[0-9]%' 
    '                THEN SUBSTRING([KPI ID], 5, LEN([KPI ID]))
    '                ELSE '0'
    '            END AS INT)
    '        ), 0) AS MaxSuffix
    '        FROM KPITable 
    '        WHERE LOWER([KPI ID]) LIKE 'test%' AND ISNUMERIC(SUBSTRING([KPI ID], 5, LEN([KPI ID]))) = 1"

    '        Using cmd As New SqlCommand(query, conn)
    '            Dim maxSuffix As Integer = Convert.ToInt32(cmd.ExecuteScalar())
    '            Dim newSuffix As Integer = maxSuffix + 1
    '            Dim newKpiId As String = $"test{newSuffix}" ' e.g., test1, test2, ...

    '            Using selectCmd As New SqlCommand("SELECT * FROM KPITable WHERE [KPI ID] = @KPI_ID", conn)
    '                selectCmd.Parameters.AddWithValue("@KPI_ID", originalKpiId)
    '                Using reader As SqlDataReader = selectCmd.ExecuteReader()
    '                    If reader.Read() Then
    '                        ' Switch to Add mode
    '                        hfIsEdit.Value = "false"
    '                        hfKPIID.Value = ""
    '                        lblFormTitle.Text = "Clone KPI"

    '                        ' Set new KPI ID
    '                        txtKPIID.Text = newKpiId
    '                        txtKPIID.Enabled = True

    '                        ' Copy other fields
    '                        txtMetric.Text = reader("KPI or Standalone Metric").ToString()
    '                        'txtKPIName.Text = reader("KPI Name").ToString()
    '                        txtShortDesc.Text = reader("KPI Short Description").ToString()
    '                        txtImpact.Text = reader("KPI Impact").ToString()
    '                        txtNumerator.Text = reader("Numerator Description").ToString()
    '                        txtDenom.Text = reader("Denominator Description").ToString()
    '                        txtUnit.Text = reader("Unit").ToString()
    '                        txtDatasource.Text = reader("Datasource").ToString()
    '                        'txtOrder.Text = reader("OrderWithinSecton").ToString()

    '                        If Not DBNull.Value.Equals(reader("KPI_Section")) Then
    '                            txtSection.Text = reader("KPI_Section").ToString()
    '                        End If
    '                        If Not DBNull.Value.Equals(reader("Constraints")) Then
    '                            txtConstraints.Text = reader("Constraints").ToString()
    '                        End If
    '                        If Not DBNull.Value.Equals(reader("Subject_ME_Email")) Then
    '                            txtSubject_ME_Email.Text = reader("Subject_ME_Email").ToString()
    '                        End If

    '                        txtComments.Text = $"[Cloned from {originalKpiId}] " & reader("Comments").ToString()

    '                        ' Flags
    '                        chkActive.Checked = (reader("Active").ToString().ToUpper() = "Y")
    '                        chkFlagDivisinal.Checked = (reader("FLAG_DIVISINAL").ToString().ToUpper() = "Y")
    '                        chkFlagVendor.Checked = (reader("FLAG_VENDOR").ToString().ToUpper() = "Y")
    '                        chkFlagEngagement.Checked = (reader("FLAG_ENGAGEMENTID").ToString().ToUpper() = "Y")
    '                        chkFlagContract.Checked = (reader("FLAG_CONTRACTID").ToString().ToUpper() = "Y")
    '                        chkFlagCostcentre.Checked = (reader("FLAG_COSTCENTRE").ToString().ToUpper() = "Y")
    '                        chkFlagDeuballvl4.Checked = (reader("FLAG_DEUBALvl4").ToString().ToUpper() = "Y")
    '                        chkFlagHRID.Checked = (reader("FLAG_HRID").ToString().ToUpper() = "Y")
    '                        chkFlagRequest.Checked = (reader("FLAG_REQUESTID").ToString().ToUpper() = "Y")

    '                        ' Dropdown
    '                        Dim objSub As String = reader("Objective/Subjective").ToString()
    '                        If Not String.IsNullOrEmpty(objSub) AndAlso ddlObjectiveSubjective.Items.FindByValue(objSub) IsNot Nothing Then
    '                            ddlObjectiveSubjective.SelectedValue = objSub
    '                        Else
    '                            ddlObjectiveSubjective.SelectedValue = ""
    '                        End If

    '                        ' Hide errors
    '                        lblKPIError.Visible = False
    '                        lblOrderError.Text = ""
    '                        lblOrderError.Style("display") = "none"
    '                        lblDuplicateMetricKPIError.Visible = False

    '                        ' Show modal
    '                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "ShowModalClone_" & Guid.NewGuid().ToString(), "showPopup(); hideKPIError();", True)
    '                    Else
    '                        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "NotFound", "alert('Original KPI not found in database.');", True)
    '                    End If
    '                End Using
    '            End Using
    '        End Using
    '    End Using
    'End Sub


    'Protected Sub btnExport_Click(sender As Object, e As EventArgs) Handles btnExport.Click
    '    Response.Clear()
    '    Response.Buffer = True
    '    Response.AddHeader("content-disposition", "attachment;filename=Test.csv")
    '    Response.Charset = ""
    '    Response.ContentType = "text/csv"

    '    Dim dt As Data.DataTable = CType(SqlDataSource1.Select(DataSourceSelectArguments.Empty), Data.DataView).Table
    '    Dim sb As New System.Text.StringBuilder()

    '    ' Function to clean text (Trim + remove arrows)
    '    Dim CleanText As Func(Of String, String) =
    '    Function(val As String) As String
    '        If val Is Nothing Then Return ""
    '        Dim result As String = val.Trim()
    '        result = result.Replace("↑", "").Replace("↓", "").Replace("▲", "").Replace("▼", "")
    '        Return result
    '    End Function

    '    ' Write headers
    '    For i As Integer = 0 To dt.Columns.Count - 1
    '        sb.Append("""" & CleanText(dt.Columns(i).ColumnName.ToString()).Replace("""", """""") & """,")
    '    Next
    '    sb.Length -= 1
    '    sb.AppendLine()

    '    ' Write data
    '    For r As Integer = 0 To dt.Rows.Count - 1
    '        For c As Integer = 0 To dt.Columns.Count - 1
    '            sb.Append("""" & CleanText(dt.Rows(r)(c).ToString()).Replace("""", """""") & """,")
    '        Next
    '        sb.Length -= 1
    '        sb.AppendLine()
    '    Next

    '    Response.Output.Write(sb.ToString())
    '    Response.Flush()
    '    Response.End()
    'End Sub





    ' Your existing override (keep it as-is)


    Public Overrides Sub VerifyRenderingInServerForm(control As Control)
        ' Verifies that the control is rendered properly
    End Sub

    ' Required override:



End Class