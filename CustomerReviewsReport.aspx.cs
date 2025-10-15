using ClosedXML.Excel;
using iTextSharp.text;
using iTextSharp.text.pdf;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Drawing.Printing;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Xml.Linq;
using Font = iTextSharp.text.Font;

namespace CustomerFeedbackSystem
{
    public partial class CustomerReviewsReport : System.Web.UI.Page
    {
        string conStr = ConfigurationManager.ConnectionStrings["ConString"].ConnectionString;
        private object reviewId;

        protected void Page_Load(object sender, EventArgs e)
        {
            
            if (!IsPostBack)
            {
                // Do NOT auto-load reviews
                gvReviews.Visible = false;
            }
        }




        protected void btnExportExcel_Click(object sender, EventArgs e)
        {
            if (gvReviews.Rows.Count == 0)
            {
                Response.Write("<script>alert('No data available to export!');</script>");
                return;
            }

            using (XLWorkbook wb = new XLWorkbook())
            {
                var ws = wb.Worksheets.Add("CustomerReviews");

                int visibleColumns = 0;
                // Header (skip Action & empty columns)
                for (int i = 0; i < gvReviews.HeaderRow.Cells.Count; i++)
                {
                    string headerText = gvReviews.HeaderRow.Cells[i].Text.Trim();
                    if (headerText.Equals("Action", StringComparison.OrdinalIgnoreCase) || headerText == "&nbsp;")
                        continue;

                    visibleColumns++;
                    ws.Cell(1, visibleColumns).Value = headerText;
                    ws.Cell(1, visibleColumns).Style.Font.Bold = true;
                    ws.Cell(1, visibleColumns).Style.Fill.BackgroundColor = XLColor.LightBlue;
                }

                // Data
                int excelRow = 2;
                foreach (GridViewRow row in gvReviews.Rows)
                {
                    int excelCol = 1;
                    for (int j = 0; j < row.Cells.Count; j++)
                    {
                        string headerText = gvReviews.HeaderRow.Cells[j].Text.Trim();
                        if (headerText.Equals("Action", StringComparison.OrdinalIgnoreCase) || headerText == "&nbsp;")
                            continue;

                        ws.Cell(excelRow, excelCol).Value = HttpUtility.HtmlDecode(row.Cells[j].Text.Trim());
                        excelCol++;
                    }
                    excelRow++;
                }

                // Footer: Total reviews
                int totalReviews = gvReviews.Rows.Count;
                ws.Cell(excelRow + 1, 1).Value = "Total Reviews:";
                ws.Cell(excelRow + 1, 2).Value = totalReviews;
                ws.Cell(excelRow + 1, 1).Style.Font.Bold = true;
                ws.Cell(excelRow + 1, 2).Style.Font.Bold = true;

                ws.Columns().AdjustToContents();

                using (MemoryStream ms = new MemoryStream())
                {
                    wb.SaveAs(ms);
                    Response.Clear();
                    Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                    Response.AddHeader("Content-Disposition", "attachment; filename=CustomerReviews.xlsx");
                    Response.BinaryWrite(ms.ToArray());
                }
            }
        }

        // Export to PDF
        protected void btnExportPDF_Click(object sender, EventArgs e)
        {
            if (gvReviews.Rows.Count == 0)
            {
                Response.Write("<script>alert('No data available to export!');</script>");
                return;
            }

            using (MemoryStream ms = new MemoryStream())
            {
                Document doc = new Document(PageSize.A4.Rotate(), 10f, 10f, 20f, 10f);
                PdfWriter writer = PdfWriter.GetInstance(doc, ms);
                doc.Open();

                // Title
                Font titleFont = FontFactory.GetFont("Arial", 14, Font.BOLD);
                Paragraph title = new Paragraph("Customer Reviews Report", titleFont)
                {
                    Alignment = Element.ALIGN_CENTER,
                    SpacingAfter = 10f
                };
                doc.Add(title);

                // Meta Info
                string exportedBy = Session["LoggedInUserName"]?.ToString() ?? "Unknown User";
                Paragraph meta = new Paragraph($"Generated on: {DateTime.Now:dd/MM/yyyy hh:mm tt} | Exported by: {exportedBy}", FontFactory.GetFont("Arial", 10, Font.ITALIC));
                meta.Alignment = Element.ALIGN_RIGHT;
                doc.Add(meta);
                doc.Add(new Paragraph("\n"));

                // Determine visible columns
                var visibleCols = new List<int>();
                for (int i = 0; i < gvReviews.HeaderRow.Cells.Count; i++)
                {
                    string headerText = gvReviews.HeaderRow.Cells[i].Text.Trim();
                    if (headerText.Equals("Action", StringComparison.OrdinalIgnoreCase) || headerText == "&nbsp;")
                        continue;
                    visibleCols.Add(i);
                }

                PdfPTable table = new PdfPTable(visibleCols.Count)
                {
                    WidthPercentage = 100
                };

                // Headers
                foreach (int colIndex in visibleCols)
                {
                    TableCell headerCell = gvReviews.HeaderRow.Cells[colIndex];
                    PdfPCell cell = new PdfPCell(new Phrase(headerCell.Text, FontFactory.GetFont("Arial", 10, Font.BOLD, BaseColor.WHITE)))
                    {
                        BackgroundColor = new BaseColor(0, 51, 102),
                        HorizontalAlignment = Element.ALIGN_CENTER
                    };
                    table.AddCell(cell);
                }

                // Data rows
                foreach (GridViewRow row in gvReviews.Rows)
                {
                    foreach (int colIndex in visibleCols)
                    {
                        string text = Server.HtmlDecode(row.Cells[colIndex].Text.Trim());
                        if (string.IsNullOrWhiteSpace(text) || text == "&nbsp;") text = "-";
                        PdfPCell pdfCell = new PdfPCell(new Phrase(text, FontFactory.GetFont("Arial", 9)))
                        {
                            HorizontalAlignment = Element.ALIGN_CENTER
                        };
                        table.AddCell(pdfCell);
                    }
                }

                // Footer total
                PdfPCell totalLabel = new PdfPCell(new Phrase("Total Reviews", FontFactory.GetFont("Arial", 10, Font.BOLD)))
                {
                    Colspan = visibleCols.Count - 1,
                    HorizontalAlignment = Element.ALIGN_RIGHT
                };
                table.AddCell(totalLabel);

                PdfPCell totalValue = new PdfPCell(new Phrase(gvReviews.Rows.Count.ToString(), FontFactory.GetFont("Arial", 10, Font.BOLD)))
                {
                    HorizontalAlignment = Element.ALIGN_CENTER
                };
                table.AddCell(totalValue);

                doc.Add(table);
                doc.Close();

                byte[] bytes = ms.ToArray();
                Response.Clear();
                Response.ContentType = "application/pdf";
                Response.AddHeader("Content-Disposition", "attachment; filename=CustomerReviews.pdf");
                Response.OutputStream.Write(bytes, 0, bytes.Length);
                Response.Flush();
                Response.End();
            }
        }



        protected void btnView_Click(object sender, EventArgs e)
        {
            string status = ddlStatus.SelectedValue; // get selected status
            LoadReviews(status);
        }

        private void LoadReviews(string statusFilter)
        {
            if (string.IsNullOrEmpty(txtStartDate.Text) || string.IsNullOrEmpty(txtEndDate.Text))
            {
                gvReviews.Visible = false;
                return;
            }

            using (SqlConnection con = new SqlConnection(conStr))
            {
                string query = @"SELECT ReviewID, FullName, Email, MobileNo, Review, Comments,
                SubmissionDate, Country, Status
                FROM CustomerReviews
                WHERE SubmissionDate BETWEEN @Start AND @End";

                if (statusFilter != "All")
                    query += " AND Status = @Status";

                query += " ORDER BY SubmissionDate DESC";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    DateTime startDate = Convert.ToDateTime(txtStartDate.Text);
                    DateTime endDate = Convert.ToDateTime(txtEndDate.Text);

                    cmd.Parameters.AddWithValue("@Start", startDate);
                    cmd.Parameters.AddWithValue("@End", endDate);

                    if (statusFilter != "All")
                        cmd.Parameters.AddWithValue("@Status", statusFilter);

                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    gvReviews.DataSource = dt;
                    gvReviews.DataBind();
                    gvReviews.Visible = dt.Rows.Count > 0;
                }
            }
        }



        protected void gvReviews_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "Approve")
            {
                int reviewId = Convert.ToInt32(e.CommandArgument);
                using (SqlConnection con = new SqlConnection(conStr))
                {
                    string query = "UPDATE CustomerReviews SET Status = 'Approved' WHERE ReviewID = @ReviewID";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.AddWithValue("@ReviewID", reviewId);
                        con.Open();
                        cmd.ExecuteNonQuery();
                        con.Close();
                    }
                }
                // ✅ Refresh GridView after approval with current filter
                LoadReviews(ddlStatus.SelectedValue);
            }
        }


        protected void gvReviews_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                string status = DataBinder.Eval(e.Row.DataItem, "Status").ToString();
                Button btn = (Button)e.Row.FindControl("btnApprove");

                if (btn != null)
                {
                    if (status.Equals("Approved", StringComparison.OrdinalIgnoreCase))
                    {
                        btn.Enabled = false;
                        btn.Text = "Approved";
                        btn.CssClass = "btn-approved";
                    }
                    else
                    {
                        btn.Enabled = true;
                        btn.Text = "Approve";
                        btn.CssClass = "btn-approve";
                    }
                }
            }
            else if (e.Row.RowType == DataControlRowType.Footer)
            {
                int totalReviews = gvReviews.Rows.Count;
                int approvedCount = 0;
                int pendingCount = 0;

                foreach (GridViewRow row in gvReviews.Rows)
                {
                    string rowStatus = row.Cells[8].Text.Trim(); // Status column index (0-based)
                    if (rowStatus.Equals("Approved", StringComparison.OrdinalIgnoreCase))
                        approvedCount++;
                    else if (rowStatus.Equals("Pending", StringComparison.OrdinalIgnoreCase))
                        pendingCount++;
                }

                // Labels in separate columns
                e.Row.Cells[4].Text = "Total Reviews:";
                e.Row.Cells[5].Text = totalReviews.ToString();

                e.Row.Cells[6].Text = "Approved:";
                e.Row.Cells[7].Text = approvedCount.ToString();

                e.Row.Cells[8].Text = "Pending:";
                e.Row.Cells[9].Text = pendingCount.ToString();

                // Center align for all
                for (int i = 4; i <= 9; i++)
                    e.Row.Cells[i].HorizontalAlign = HorizontalAlign.Center;

                // Optional styling
                e.Row.BackColor = System.Drawing.Color.LightGray;
                e.Row.Font.Bold = true;
            }
        }
    }
}
