<%@ Page Title="" Language="C#" MasterPageFile="~/CUFS.Master" AutoEventWireup="true"
    CodeBehind="CustomerReviewsReport.aspx.cs"
    Inherits="CustomerFeedbackSystem.CustomerReviewsReport" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
    Customer Reviews Report
</asp:Content>

<asp:Content ID="PageTitleContent" ContentPlaceHolderID="PageTitleContent" runat="server">
    Customer Reviews Report
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">
    <!-- External Stylesheet -->
    <link rel="stylesheet" type="text/css" href="Css/CustomerReviewReport.css" />

    <main class="p-6" style="width: 100%; max-width: 1800px; margin: auto;">
        <section class="bg-white shadow-md rounded-lg">
            <div class="section-header">Customer Reviews Report</div>

            <!-- Filter Section -->
            <div class="filter-container" id="reportFilter">
                <label for="txtStartDate">Start Date:</label>
                <asp:TextBox ID="txtStartDate" runat="server" CssClass="date-picker"></asp:TextBox>

                <label for="txtEndDate">End Date:</label>
                <asp:TextBox ID="txtEndDate" runat="server" CssClass="date-picker"></asp:TextBox>

                <label for="ddlStatus">Status:</label>
<asp:DropDownList ID="ddlStatus" runat="server" AutoPostBack="false">
    <asp:ListItem Text="All" Value="All" />
    <asp:ListItem Text="Pending" Value="Pending" />
    <asp:ListItem Text="Approved" Value="Approved" />
</asp:DropDownList>

                <!-- Export Buttons Section -->
<div class="export-buttons">
    <asp:Button runat="server" Text="Export to Excel" OnClick="btnExportExcel_Click" CssClass="btn-export-excel" />
    <asp:Button runat="server" Text="Export to PDF" OnClick="btnExportPDF_Click" CssClass="btn-export-pdf" />
</div>

                <asp:Button runat="server" Text="View" OnClientClick="return validateDates();" 
                    OnClick="btnView_Click" CssClass="btn-filter" />
            </div>

            <!-- GridView -->
            <div class="table-container">
             <asp:GridView ID="gvReviews" runat="server" AutoGenerateColumns="False"
    CssClass="border-table" OnRowCommand="gvReviews_RowCommand"
    OnRowDataBound="gvReviews_RowDataBound" ShowFooter="True"
    DataKeyNames="ReviewID,Status">

    <Columns>
        <asp:BoundField DataField="ReviewID" HeaderText="Review ID" />
        <asp:BoundField DataField="FullName" HeaderText="Full Name" />
        <asp:BoundField DataField="Email" HeaderText="Email" />
        <asp:BoundField DataField="MobileNo" HeaderText="Mobile No" />
        <asp:BoundField DataField="Review" HeaderText="Rating" />
        <asp:BoundField DataField="Comments" HeaderText="Comments" />
        <asp:BoundField DataField="Country" HeaderText="Country" />
        <asp:BoundField DataField="SubmissionDate" HeaderText="Submitted On"
            DataFormatString="{0:yyyy-MM-dd HH:mm}" HtmlEncode="False" />
        <asp:BoundField DataField="Status" HeaderText="Status" />
        <asp:TemplateField HeaderText="Action">
            <ItemTemplate>
                <asp:Button ID="btnApprove" runat="server" Text="Approve"
                    CommandName="Approve" CommandArgument='<%# Eval("ReviewID") %>'
                    CssClass="btn-approve" />
            </ItemTemplate>
        </asp:TemplateField>
      
        <asp:TemplateField>
            <FooterTemplate>
                <asp:Label ID="lblStatusSummary" runat="server" Text=""></asp:Label>
            </FooterTemplate>
        </asp:TemplateField>
    </Columns>
    <FooterStyle BackColor="#f8f9fa" Font-Bold="true" />
</asp:GridView>


            </div>
        </section>
    </main>

    <!-- Date Validation Script -->
 <script type="text/javascript">
     function validateDates() {
         var startDate = document.getElementById('<%= txtStartDate.ClientID %>').value;
        var endDate = document.getElementById('<%= txtEndDate.ClientID %>').value;
        var status = document.getElementById('<%= ddlStatus.ClientID %>').value;

         if (startDate === "" || endDate === "") {
             alert("Please select both Start Date and End Date.");
             return false;
         }

         if (new Date(startDate) > new Date(endDate)) {
             alert("Start Date cannot be greater than End Date.");
             return false;
         }

         if (status === "") {
             alert("Please select a status.");
             return false;
         }

         return true;
     }

     window.onload = function () {
         document.getElementById('<%= txtStartDate.ClientID %>').type = 'date';
        document.getElementById('<%= txtEndDate.ClientID %>').type = 'date';
     }
 </script>

</asp:Content>
