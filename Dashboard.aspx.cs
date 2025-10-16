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
        public static List<DailyReview> GetMonthlyReviewData()
        {
            List<DailyReview> list = new List<DailyReview>();

            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                // Get the first and last day of the current month
                DateTime firstDay = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
                DateTime lastDay = firstDay.AddMonths(1).AddDays(-1);

                // Query daily counts for the current month
                using (SqlCommand cmd = new SqlCommand(@"
            SELECT DAY(SubmissionDate) AS DayNum, COUNT(*) AS Count
            FROM CustomerReviews
            WHERE SubmissionDate >= @FirstDay AND SubmissionDate <= @LastDay
            GROUP BY DAY(SubmissionDate)
            ORDER BY DayNum", con))
                {
                    cmd.Parameters.AddWithValue("@FirstDay", firstDay);
                    cmd.Parameters.AddWithValue("@LastDay", lastDay);

                    SqlDataReader reader = cmd.ExecuteReader();

                    // Initialize all 31 days with 0 counts (to show empty days too)
                    int daysInMonth = DateTime.DaysInMonth(DateTime.Now.Year, DateTime.Now.Month);
                    for (int i = 1; i <= daysInMonth; i++)
                    {
                        list.Add(new DailyReview { Day = i, Count = 0 });
                    }

                    while (reader.Read())
                    {
                        int day = Convert.ToInt32(reader["DayNum"]);
                        int count = Convert.ToInt32(reader["Count"]);

                        // Update matching day
                        list.Find(d => d.Day == day).Count = count;
                    }
                }
            }

            return list;
        }

        public class DailyReview
        {
            public int Day { get; set; }
            public int Count { get; set; }
        }


        [WebMethod]
        public static int[] GetRatingDistribution()
        {
            int[] ratings = new int[6]; // index 0 = no review, 1–5 = star counts

            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                // Get total number of reviews for today
                int totalReviewsToday;
                using (SqlCommand totalCmd = new SqlCommand(
                    "SELECT COUNT(*) FROM CustomerReviews WHERE CAST(SubmissionDate AS DATE) = CAST(GETDATE() AS DATE)", con))
                {
                    totalReviewsToday = (int)totalCmd.ExecuteScalar();
                }

                // If there are no reviews today, make the pie chart dark blue (no reviews)
                if (totalReviewsToday == 0)
                {
                    ratings[0] = 1; // One slice for “No Review”
                    return ratings;
                }

                // Count today’s reviews grouped by rating 1–5
                using (SqlCommand cmd = new SqlCommand(
                    @"SELECT Review, COUNT(*) AS Count 
              FROM CustomerReviews 
              WHERE CAST(SubmissionDate AS DATE) = CAST(GETDATE() AS DATE)
              AND Review BETWEEN 1 AND 5
              GROUP BY Review", con))
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    int totalRated = 0;
                    while (reader.Read())
                    {
                        int review = Convert.ToInt32(reader["Review"]);
                        int count = Convert.ToInt32(reader["Count"]);
                        ratings[review] = count;
                        totalRated += count;
                    }

                    // Unrated or 0-review entries for today
                    ratings[0] = totalReviewsToday - totalRated;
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
