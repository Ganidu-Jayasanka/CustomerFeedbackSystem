<%@ Page Title="" Language="C#" MasterPageFile="~/CUFS.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="CustomerFeedbackSystem.Reports" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Report
</asp:Content>

<asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
    Report
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">   
   
        <!-- Link to External Stylesheet for Custom Styling -->
    <link rel="stylesheet" type="text/css" href="Css/Report.css">

    <hr />

    <!-- Navigation Menu for Reports -->
    <nav>
        <ul class="report-list">
            <li>
                <asp:HyperLink NavigateUrl="CustomerReviewsReport.aspx" runat="server" CssClass="report-link">
                    <div class="report-button">
                    <img src="/Image/CustomerReview.gif" class="sidebar-image" alt="Customer Reviews Report"/>
                    <asp:Label runat="server" CssClass="Report">Customer Reviews Report</asp:Label>
                </div>
             </asp:HyperLink>
            </li>

           
        </ul>
    </nav>

    <hr />

   <script type="text/javascript">
    function showAccessDeniedMessage() {
        // Create a div or alert to display the "You have no permission to access" message
        var messageDiv = document.createElement("div");
        messageDiv.style.position = "fixed";
        messageDiv.style.top = "50%";
        messageDiv.style.left = "50%";
        messageDiv.style.transform = "translate(-50%, -50%)";
        messageDiv.style.backgroundColor = "#f44336";
        messageDiv.style.color = "#fff";
        messageDiv.style.padding = "20px";
        messageDiv.style.borderRadius = "5px";
        messageDiv.style.zIndex = "9999";
        messageDiv.style.fontSize = "16px";
        messageDiv.innerHTML = "You do not have permission to access this page.";

        // Append the message div to the body
        document.body.appendChild(messageDiv);

        // Optionally, you can redirect after showing the message
        setTimeout(function() {
            window.location.href = "/";  // Redirect to the home page after 3 seconds
        }, 3000);  // 3000 milliseconds = 3 seconds
    }
   </script>

</asp:Content>

