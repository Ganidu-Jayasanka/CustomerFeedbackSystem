using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Web.Services;
using System.Web.UI;

namespace CustomerFeedbackSystem
{
    public partial class Dashboard : Page
    {
        static string connStr = System.Configuration.ConfigurationManager.ConnectionStrings["ConString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindLatestReviews();
            }
        }

        private void BindLatestReviews()
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                string query = @"SELECT TOP 5 SubmissionDate, FullName, Comments, Review
                         FROM CustomerReviews
                         WHERE CAST(SubmissionDate AS DATE) = CAST(GETDATE() AS DATE)
                         ORDER BY SubmissionDate DESC";

                SqlCommand cmd = new SqlCommand(query, con);
                con.Open();
                SqlDataReader reader = cmd.ExecuteReader();
                gvLatestReviews.DataSource = reader;
                gvLatestReviews.DataBind();
            }
        }


        [WebMethod]
        public static int GetTodayReviewCount()
        {
            int count = 0;
            using (SqlConnection con = new SqlConnection(connStr))
            using (SqlCommand cmd = new SqlCommand(
                "SELECT COUNT(*) FROM CustomerReviews WHERE CAST(SubmissionDate AS DATE) = CAST(GETDATE() AS DATE)", con))
            {
                con.Open();
                count = (int)cmd.ExecuteScalar();
            }
            return count;
        }

        [WebMethod]
        public static List<MonthlyReview> GetMonthlyReviewData()
        {
            List<MonthlyReview> list = new List<MonthlyReview>();
            using (SqlConnection con = new SqlConnection(connStr))
            using (SqlCommand cmd = new SqlCommand(
                @"SELECT FORMAT(SubmissionDate,'yyyy-MM') AS Month, COUNT(*) AS Count
                  FROM CustomerReviews
                  GROUP BY FORMAT(SubmissionDate,'yyyy-MM')
                  ORDER BY Month", con))
            {
                con.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        list.Add(new MonthlyReview
                        {
                            Month = reader["Month"].ToString(),
                            Count = Convert.ToInt32(reader["Count"])
                        });
                    }
                }
            }
            return list;
        }

        [WebMethod]
        public static int[] GetRatingDistribution()
        {
            int[] ratings = new int[6]; // 0 reviews + 1-5
            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                // First query for 1-5 ratings
                using (SqlCommand cmd = new SqlCommand(
                    "SELECT Review, COUNT(*) AS Count FROM CustomerReviews WHERE Review BETWEEN 1 AND 5 GROUP BY Review", con))
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    int total = 0;
                    while (reader.Read())
                    {
                        int review = Convert.ToInt32(reader["Review"]);
                        int count = Convert.ToInt32(reader["Count"]);
                        ratings[review] = count;
                        total += count;
                    }

                    reader.Close(); // Close reader before next command
                    // 0 reviews (no rating)
                    using (SqlCommand cmd2 = new SqlCommand("SELECT COUNT(*) FROM CustomerReviews", con))
                    {
                        int allReviews = (int)cmd2.ExecuteScalar();
                        ratings[0] = allReviews - total;
                    }
                }
            }

            return ratings;
        }

        public class MonthlyReview
        {
            public string Month { get; set; }
            public int Count { get; set; }
        }
    }
}
