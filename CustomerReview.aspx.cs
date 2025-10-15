using System;
using System.Data.SqlClient;
using System.Configuration;

using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
namespace CustomerFeedbackSystem
{
    public partial class CustomerReview : System.Web.UI.Page
    {
        string connectionString = ConfigurationManager.ConnectionStrings["ConString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            Page.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;
            if (!IsPostBack)
            {
                // Show SweetAlert2 success message
                ScriptManager.RegisterStartupScript(this, GetType(), "Popup", "showSuccessPopup();", true);
            }
        }


        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtFullName.Text) ||
                string.IsNullOrWhiteSpace(txtComments.Text) ||
                string.IsNullOrWhiteSpace(hfRating.Value))
            {
                // Show simple alert if required fields missing
                ScriptManager.RegisterStartupScript(this, this.GetType(), "alertMissing", "alert('Please fill all required fields.');", true);
                return;
            }

            using (SqlConnection con = new SqlConnection(connectionString))
            {
                string query = "INSERT INTO CustomerReviews (FullName, Email, MobileNo, Country, Review, Comments, SubmissionDate, Status) " +
                               "VALUES (@FullName, @Email, @MobileNo, @Country, @Review, @Comments, @SubmissionDate, @Status)";
                SqlCommand cmd = new SqlCommand(query, con);
                cmd.Parameters.AddWithValue("@FullName", txtFullName.Text);
                cmd.Parameters.AddWithValue("@Email", txtEmail.Text);
                cmd.Parameters.AddWithValue("@MobileNo", txtMobile.Text);
                cmd.Parameters.AddWithValue("@Country", txtCountry.Text);
                cmd.Parameters.AddWithValue("@Review", hfRating.Value);
                cmd.Parameters.AddWithValue("@Comments", txtComments.Text);
                cmd.Parameters.AddWithValue("@SubmissionDate", DateTime.Now);
                cmd.Parameters.AddWithValue("@Status", "Pending");

                con.Open();
                cmd.ExecuteNonQuery();
                con.Close();
            }

            // Clear the form first
            ClearForm();

            // Show SweetAlert2 green tick popup
            string script = @"Swal.fire({
                        icon: 'success',
                        title: 'Thank You!',
                        text: 'Your feedback has been successfully submitted.',
                        showConfirmButton: false,
                        timer: 3000,
                        background: '#f8f9fa',
                        color: '#000',
                        timerProgressBar: true
                     });";
            ScriptManager.RegisterStartupScript(this, this.GetType(), "successPopup", script, true);
        }


        private void ClearForm()
        {
            txtFullName.Text = "";
            txtEmail.Text = "";
            txtMobile.Text = "";
            txtComments.Text = "";
            txtCountry.Text = "";
            hfRating.Value = "";
        }
    }
}
