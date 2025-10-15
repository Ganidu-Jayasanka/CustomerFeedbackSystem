<%@ Page Title="" Language="C#" MasterPageFile="~/CUFS.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="CustomerFeedbackSystem.Settings" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Settings
</asp:Content>
<asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
    Settings
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
   
    <!-- Link to External Stylesheet for Custom Styling -->
    <link rel="stylesheet" type="text/css" href="Css/Settings.css">
    

 <!-- Navigation Menu for Reports -->
<nav>
    <ul class="report-list">
        <li>
            <asp:HyperLink NavigateUrl="ManageUser.aspx" runat="server" CssClass="report-link">
                <div class="report-button">
                    <img src="/Image/UserManagement.gif" class="sidebar-image" alt="Manage Users"/>
                    <asp:Label runat="server" CssClass="Setting">Manage Users</asp:Label>
                </div>
            </asp:HyperLink>
        </li>

        <li>
            <asp:HyperLink NavigateUrl="AssignUserPrivileges.aspx" runat="server" CssClass="report-link">
                <div class="report-button">
                    <img src="/Image/AssignPriviledge.gif" class="sidebar-image" alt="Assign User Privileges"/>
                    <asp:Label runat="server" CssClass="Report">Assign User Privileges</asp:Label>
                </div>
            </asp:HyperLink>
        </li>

       
    </ul>
</nav>
</asp:Content>
