<%@ Control Language="vb" AutoEventWireup="false" CodeBehind="MultiSelectFilter.ascx.vb" Inherits="KPI1.MultiSelectFilter" %>

<style>
.ms-clear {
    margin-left: 4px;
    font-size: 14px;
    color: #888;
    text-decoration: none;
    vertical-align: middle;
}
.ms-clear:hover {
    color: #d00;
}
</style>

<div style="margin-bottom:15px;">



<%--   This is Sri hari--%>

   <%-- <div class="ms-wrapper">--%>


<div style="margin-bottom:15px;" 
     class="ms-wrapper" 
     data-filter-id="<%= Me.ClientID %>" 
     <%= If(IsSingleSelect, "data-single-select=""true""", "") %>>

    <!-- Filter Title -->
    <asp:Label ID="lblTitle" runat="server" CssClass="ms-title"></asp:Label>

    <!-- Selected Value TextBox -->
    <asp:TextBox ID="txtSelected" runat="server"
                 CssClass="ms-text"
                 ReadOnly="true"></asp:TextBox>

    <!-- Dropdown Toggle Button -->
<%--    <asp:LinkButton ID="btnToggle" runat="server"
                    CssClass="ms-btn">▼</asp:LinkButton>--%>

    <asp:LinkButton ID="btnToggle" runat="server"
                CssClass="ms-btn"
                OnClientClick="return false;">▼</asp:LinkButton>

    <!-- Dropdown Panel -->
    <div id="pnlList" runat="server" class="ms-panel">
        <asp:CheckBoxList ID="CheckBoxList" runat="server"
                          CssClass="ms-list" ></asp:CheckBoxList>

    </div>
        
</div>


</div>