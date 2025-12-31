
Imports System
Imports System.Data
Imports System.Data.SqlClient
Imports DevExpress.Web

Public Class AdminReport
    Inherits System.Web.UI.Page

    Private ReadOnly Property ConnStr As String
        Get
            Return System.Configuration.ConfigurationManager.ConnectionStrings("MyDbConnection").ConnectionString
        End Get
    End Property

    Private isBindingGroups As Boolean = False

    Protected Sub Page_Load(sender As Object, e As EventArgs) Handles Me.Load
        If Not IsPostBack Then
            BindKPIGrid()
            BindGroupsGrid()
        Else
            Dim eventTarget = Request("__EVENTTARGET")
            Dim eventArg = Request("__EVENTARGUMENT")
            If eventTarget = "AddKPI" AndAlso Not String.IsNullOrEmpty(eventArg) Then
                BindGroupsGrid() '
                LoadKPISelectionPopup(Convert.ToInt32(eventArg))
            End If
        End If
    End Sub

    ' === KPI Grid ===
    Private Sub BindKPIGrid(Optional filter As String = "")
        Dim sql As String = "SELECT [ID], [KPI_Section] AS KPI_Section, [KPI ID] AS KPI_ID FROM [dbo].[KPITable] ORDER BY [KPI ID]"
        Dim dt As New DataTable()
        Using cn As New SqlConnection(ConnStr)
            Using da As New SqlDataAdapter(sql, cn)
                da.Fill(dt)
            End Using
        End Using
        gvKPI.DataSource = dt
        gvKPI.DataBind()
    End Sub

    ' === Groups Grid ===
    Private Sub BindGroupsGrid()
        If isBindingGroups Then Exit Sub
        isBindingGroups = True
        Try
            Dim sql As String = "SELECT DISTINCT GroupID, GroupName FROM KPI_Groups ORDER BY GroupID"
            Dim dt As New DataTable()
            Using cn As New SqlConnection(ConnStr)
                Using da As New SqlDataAdapter(sql, cn)
                    da.Fill(dt)
                End Using
            End Using
            gvGroups.DataSource = dt
            gvGroups.DataBind()
        Finally
            isBindingGroups = False
        End Try
    End Sub

    ' === Create New Group ===
    Protected Sub btnGroup_Click(sender As Object, e As EventArgs)
        Dim newGroupName As String = "Group " & (GetNextGroupNumber())
        Dim newGroupID As Integer
        Dim selectedKPIs As List(Of Object) = gvKPI.GetSelectedFieldValues("KPI_ID")

        Using cn As New SqlConnection(ConnStr)
            cn.Open()
            Using cmdGroup As New SqlCommand("INSERT INTO KPI_Groups (GroupName) OUTPUT INSERTED.GroupID VALUES (@GroupName)", cn)
                cmdGroup.Parameters.AddWithValue("@GroupName", newGroupName)
                newGroupID = Convert.ToInt32(cmdGroup.ExecuteScalar())
            End Using

            For Each obj In selectedKPIs
                Using cmd As New SqlCommand("INSERT INTO KPI_GroupMembers (GroupID, KPI_ID) VALUES (@GroupID, @KPI_ID)", cn)
                    cmd.Parameters.AddWithValue("@GroupID", newGroupID)
                    cmd.Parameters.AddWithValue("@KPI_ID", obj.ToString())
                    cmd.ExecuteNonQuery()
                End Using
            Next
        End Using

        gvKPI.Selection.UnselectAll()
        BindGroupsGrid()
    End Sub

    Private Function GetNextGroupNumber() As Integer
        Dim sql As String = "SELECT COUNT(*) FROM KPI_Groups"
        Using cn As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand(sql, cn)
                cn.Open()
                Return Convert.ToInt32(cmd.ExecuteScalar()) + 1
            End Using
        End Using
    End Function

    ' === Groups Events ===
    Protected Sub gvGroups_RowDeleting(sender As Object, e As DevExpress.Web.Data.ASPxDataDeletingEventArgs)
        Dim groupId As Integer = Convert.ToInt32(e.Keys("GroupID"))
        Using cn As New SqlConnection(ConnStr)
            cn.Open()
            Using cmd As New SqlCommand("DELETE FROM KPI_GroupMembers WHERE GroupID=@GroupID", cn)
                cmd.Parameters.AddWithValue("@GroupID", groupId)
                cmd.ExecuteNonQuery()
            End Using
            Using cmd As New SqlCommand("DELETE FROM KPI_Groups WHERE GroupID=@GroupID", cn)
                cmd.Parameters.AddWithValue("@GroupID", groupId)
                cmd.ExecuteNonQuery()
            End Using
        End Using
        e.Cancel = True
        BindGroupsGrid()
    End Sub

    Protected Sub gvGroups_RowUpdating(sender As Object, e As DevExpress.Web.Data.ASPxDataUpdatingEventArgs)
        Dim groupId As Integer = Convert.ToInt32(e.Keys("GroupID"))
        Dim newName As String = Convert.ToString(e.NewValues("GroupName"))

        Using cn As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand("UPDATE KPI_Groups SET GroupName=@GroupName WHERE GroupID=@GroupID", cn)
                cmd.Parameters.AddWithValue("@GroupName", newName)
                cmd.Parameters.AddWithValue("@GroupID", groupId)
                cn.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using

        e.Cancel = True
        gvGroups.CancelEdit()
        BindGroupsGrid()
    End Sub

    ' === KPI Popup Load ===
    Private Sub LoadKPISelectionPopup(groupId As Integer)
        hdnSelectedGroupId.Value = groupId.ToString()
        Dim allKpi As New DataTable()

        ' Fetch all KPIs
        Using cn As New SqlConnection(ConnStr)
            Using da As New SqlDataAdapter("SELECT [KPI ID] AS KPI_ID, [KPI_Section] AS KPI_Section FROM KPITable ORDER BY [KPI ID]", cn)
                da.Fill(allKpi)
            End Using
        End Using

        ' Fetch existing KPIs for this group
        Dim existing As New List(Of String)
        Using cn As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand("SELECT KPI_ID FROM KPI_GroupMembers WHERE GroupID=@GroupID", cn)
                cmd.Parameters.AddWithValue("@GroupID", groupId)
                cn.Open()
                Using rdr = cmd.ExecuteReader()
                    While rdr.Read()
                        existing.Add(rdr("KPI_ID").ToString())
                    End While
                End Using
            End Using
        End Using

        chkKPIList.Items.Clear()

        ' First add selected KPIs (preselected + newly selected)
        For Each row As DataRow In allKpi.Rows
            Dim value As String = row("KPI_ID").ToString()
            If existing.Contains(value) Then
                Dim displayText As String = $"{row("KPI_Section")} – {row("KPI_ID")}"
                Dim item As New DevExpress.Web.ListEditItem(displayText, value)
                item.Selected = True
                chkKPIList.Items.Add(item)
            End If
        Next

        ' Then add unselected KPIs
        For Each row As DataRow In allKpi.Rows
            Dim value As String = row("KPI_ID").ToString()
            If Not existing.Contains(value) Then
                Dim displayText As String = $"{row("KPI_Section")} – {row("KPI_ID")}"
                Dim item As New DevExpress.Web.ListEditItem(displayText, value)
                item.Selected = False
                chkKPIList.Items.Add(item)
            End If
        Next

        popupAddKPI.ShowOnPageLoad = True
    End Sub


    Protected Sub btnSaveKPI_Click(sender As Object, e As EventArgs)
        Dim groupId As Integer = Convert.ToInt32(hdnSelectedGroupId.Value)
        Dim selected = chkKPIList.SelectedValues.Cast(Of String)().ToList()

        Using cn As New SqlConnection(ConnStr)
            cn.Open()
            Using cmdDel As New SqlCommand("DELETE FROM KPI_GroupMembers WHERE GroupID=@GroupID", cn)
                cmdDel.Parameters.AddWithValue("@GroupID", groupId)
                cmdDel.ExecuteNonQuery()
            End Using

            For Each kpiId In selected
                Using cmdAdd As New SqlCommand("INSERT INTO KPI_GroupMembers (GroupID, KPI_ID) VALUES (@GroupID, @KPI_ID)", cn)
                    cmdAdd.Parameters.AddWithValue("@GroupID", groupId)
                    cmdAdd.Parameters.AddWithValue("@KPI_ID", kpiId)
                    cmdAdd.ExecuteNonQuery()
                End Using
            Next
        End Using

        popupAddKPI.ShowOnPageLoad = False
        BindGroupsGrid()
    End Sub

    ' === Nested Members Grid ===
    Protected Sub gvGroupMembers_BeforePerformDataSelect(sender As Object, e As EventArgs)
        Dim detailGrid As ASPxGridView = CType(sender, ASPxGridView)
        Dim groupId As Integer = Convert.ToInt32((CType(detailGrid.NamingContainer, GridViewDetailRowTemplateContainer)).KeyValue)
        Dim sql As String = "SELECT gm.KPI_ID FROM KPI_GroupMembers gm INNER JOIN KPITable k ON gm.KPI_ID = k.[KPI_ID] WHERE gm.GroupID = @GroupID ORDER BY gm.KPI_ID"

        Dim dt As New DataTable()
        Using cn As New SqlConnection(ConnStr)
            Using da As New SqlDataAdapter(sql, cn)
                da.SelectCommand.Parameters.AddWithValue("@GroupID", groupId)
                da.Fill(dt)
            End Using
        End Using
        detailGrid.DataSource = dt
    End Sub

    Protected Sub gvGroupMembers_RowDeleting(sender As Object, e As DevExpress.Web.Data.ASPxDataDeletingEventArgs)
        Dim detailGrid As ASPxGridView = CType(sender, ASPxGridView)
        Dim groupId As Integer = Convert.ToInt32((CType(detailGrid.NamingContainer, GridViewDetailRowTemplateContainer)).KeyValue)
        Dim kpiId As String = e.Keys("KPI_ID").ToString()

        Using cn As New SqlConnection(ConnStr)
            Using cmd As New SqlCommand("DELETE FROM KPI_GroupMembers WHERE GroupID=@GroupID AND KPI_ID=@KPI_ID", cn)
                cmd.Parameters.AddWithValue("@GroupID", groupId)
                cmd.Parameters.AddWithValue("@KPI_ID", kpiId)
                cn.Open()
                cmd.ExecuteNonQuery()
            End Using
        End Using

        e.Cancel = True
        detailGrid.DataBind()
    End Sub

    ' === Pager Events ===
    Protected Sub gvKPI_PageIndexChanged(sender As Object, e As EventArgs)
        BindKPIGrid()
    End Sub

    Protected Sub gvGroups_PageIndexChanged(sender As Object, e As EventArgs)
        BindGroupsGrid()
    End Sub

    Protected Sub gvGroups_DataBinding(sender As Object, e As EventArgs)
        BindGroupsGrid()
    End Sub


    ' Add this method to the AdminReport class in AdminReport.aspx.vb
    Protected Sub gvGroups_CustomCallback(sender As Object, e As DevExpress.Web.ASPxGridViewCustomCallbackEventArgs)
        Dim grid As DevExpress.Web.ASPxGridView = CType(sender, DevExpress.Web.ASPxGridView)
        If String.IsNullOrEmpty(e.Parameters) Then Return

        Dim parts = e.Parameters.Split("~"c)
        If parts.Length <> 3 Then Return

        If parts(0) = "update" Then
            Dim groupId As Integer = Convert.ToInt32(parts(1))
            Dim newName As String = Uri.UnescapeDataString(parts(2))

            Using cn As New SqlConnection(ConnStr)
                cn.Open()

                ' 🔍 Check for duplicate group name (excluding current group)
                Using checkCmd As New SqlCommand("SELECT COUNT(*) FROM KPI_Groups WHERE GroupName = @GroupName AND GroupID <> @GroupID", cn)
                    checkCmd.Parameters.AddWithValue("@GroupName", newName)
                    checkCmd.Parameters.AddWithValue("@GroupID", groupId)
                    Dim exists As Integer = Convert.ToInt32(checkCmd.ExecuteScalar())
                    If exists > 0 Then
                        ' ❌ Duplicate found — send message to client
                        grid.JSProperties("cpError") = "Duplicate"
                        ' Inside gvGroups_CustomCallback, after successful update:
                        grid.JSProperties("cpUpdateSuccess") = "true"
                        grid.JSProperties("cpUpdatedGroupID") = groupId.ToString()
                        grid.JSProperties("cpNewGroupName") = newName
                        Return
                    End If
                End Using

                ' ✅ Update only if not duplicate
                Using cmd As New SqlCommand("UPDATE KPI_Groups SET GroupName=@GroupName WHERE GroupID=@GroupID", cn)
                    cmd.Parameters.AddWithValue("@GroupName", newName)
                    cmd.Parameters.AddWithValue("@GroupID", groupId)
                    cmd.ExecuteNonQuery()
                End Using
            End Using

            BindGroupsGrid()
        End If


        grid.DataBind()
    End Sub

End Class
