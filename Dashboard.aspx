<%@ Page Title="" Language="C#" MasterPageFile="~/CUFS.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="CustomerFeedbackSystem.Dashboard" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="TitleContent" runat="server">
  Dashboard
</asp:Content>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<style>
    /* Card table scroll */
    .table-responsive {
        max-height: 250px;
        overflow-y: auto;
        width: 100%;
    }

    /* Latest reviews table styling */
    .latest-reviews {
        width: 100%; /* Expand full width */
        border-collapse: separate !important; /* Fix Bootstrap conflicts */
    }

    /* Table header styling */
    .latest-reviews th {
        background-color: #007bff;
        color: #fff;
        font-weight: 600;
        text-align: center;
        position: sticky;  /* Keep header on scroll */
        top: 0;
        z-index: 1;
    }

    /* Table row styling */
    .latest-reviews tr {
        background-color: #fff; /* White background for rows */
    }

    /* Table cell styling */
    .latest-reviews td {
        vertical-align: middle;
        font-size: 0.95rem;
        text-align: center;
    }

    /* Highlight rating column */
    .latest-reviews td:nth-child(4) {
        font-weight: 600;
        color: #007bff;
    }

    /* Stylish main heading */
h2.text-center {
    font-family: 'Poppins', sans-serif;
    font-weight: 800;
    font-size: 2.5rem;
    background: linear-gradient(90deg, #007bff, #00b050);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    text-shadow: 1px 1px 5px rgba(0,0,0,0.1);
    transition: transform 0.3s;
}

h2.text-center:hover {
    transform: scale(1.05);
}

/* Stylish subheadings inside cards */
.card h6 {
    font-family: 'Poppins', sans-serif;
    font-weight: 700;
    font-size: 1rem;
    color: #007bff;
    position: relative;
    display: inline-block;
    padding-bottom: 5px;
}

.card h6::after {
    content: '';
    width: 50%;
    height: 3px;
    background: #00b050;
    display: block;
    margin: 3px auto 0 auto;
    border-radius: 3px;
}

/* Card styling enhancement */
.card.shadow {
    border-radius: 15px;
    transition: transform 0.3s, box-shadow 0.3s;
}

.card.shadow:hover {
    transform: translateY(-5px);
    box-shadow: 0 15px 35px rgba(0, 0, 0, 0.25);
}

</style>


    <div class="container mt-4">
    
        
        <h2 class="text-center mb-4">WELCOME TO CUSTOMER FEEDBACK DASHBOARD </h2>

        <div class="row">
            <!-- Today's Review Count -->
            <div class="col-md-3 mb-3">
                <div class="card shadow p-3 text-center">
                    <h6>Today's Reviews</h6>
                    <h2 id="reviewCount" class="text-primary">0</h2>
                </div>
            </div>

            <!-- Monthly Review Bar Chart -->
            <div class="col-md-9 mb-3">
                <div class="card shadow p-2">
                    <h6 class="text-center mb-2">Monthly Reviews</h6>
                    <canvas id="monthlyReviewChart" height="75"></canvas>
                </div>
            </div>
        </div>

        <div class="row">
           <!-- Rating Pie Chart -->
<div class="col-md-6 mb-3">
    <div class="card shadow p-2" style="height: 300px;"> <!-- fixed height for smaller chart -->
        <h6 class="text-center mb-2">Today's Rating Distribution</h6>
        <div style="height: 100%; width: 100%;">
            <canvas id="ratingPieChart"></canvas>
        </div>
    </div>
</div>


            <!-- Latest 5 Reviews -->
            <div class="col-md-6 mb-3">
                <div class="card shadow p-2">
                    <h6 class="text-center mb-2">Latest Reviews</h6>
                    <div class="table-responsive">
                     <asp:GridView ID="gvLatestReviews" runat="server"
    CssClass="table table-bordered table-striped table-hover align-middle text-center latest-reviews"
    AutoGenerateColumns="False" PageSize="5" GridLines="None">
    <Columns>
        <asp:BoundField DataField="SubmissionDate" HeaderText="Submitted On"
            DataFormatString="{0:yyyy-MM-dd HH:mm}" HtmlEncode="False" />
        <asp:BoundField DataField="FullName" HeaderText="Full Name" />
        <asp:BoundField DataField="Comments" HeaderText="Comments" />
        <asp:BoundField DataField="Review" HeaderText="Rating" />
    </Columns>
</asp:GridView>



                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="ScriptsContent" ContentPlaceHolderID="ScriptsContent" runat="server">

    
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script>
        document.addEventListener("DOMContentLoaded", function () {

            // Today's reviews count
            fetch('Dashboard.aspx/GetTodayReviewCount', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' }
            })
                .then(r => r.json())
                .then(data => { document.getElementById("reviewCount").textContent = data.d; });

            // Daily review bar chart for current month
            fetch('Dashboard.aspx/GetMonthlyReviewData', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' }
            })
                .then(r => r.json())
                .then(data => {
                    const ctx = document.getElementById("monthlyReviewChart").getContext("2d");

                    // Get month and year label dynamically
                    const today = new Date();
                    const monthName = today.toLocaleString('default', { month: 'long' });
                    const year = today.getFullYear();

                    new Chart(ctx, {
                        type: 'bar',
                        data: {
                            labels: data.d.map(x => x.Day),
                            datasets: [{
                                label: `${monthName} ${year} Reviews`,
                                data: data.d.map(x => x.Count),
                                backgroundColor: 'rgba(54, 162, 235, 0.7)',
                                borderColor: 'rgba(54, 162, 235, 1)',
                                borderWidth: 1,
                                borderRadius: 4
                            }]
                        },
                        options: {
                            responsive: true,
                            animation: { duration: 1000 },
                            plugins: {
                                legend: { display: true, position: 'top' },
                                title: {
                                    display: true,
                                    text: `Daily Reviews for ${monthName} ${year}`,
                                    font: { size: 16, weight: 'bold' }
                                }
                            },
                            scales: {
                                x: {
                                    title: {
                                        display: true,
                                        text: 'Day of Month'
                                    }
                                },
                                y: {
                                    beginAtZero: true,
                                    title: {
                                        display: true,
                                        text: 'No. of Reviews'
                                    }
                                }
                            }
                        }
                    });
                });

            // Ratings pie chart
            fetch('Dashboard.aspx/GetRatingDistribution', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' }
            })
                .then(r => r.json())
                .then(data => {
                    const ctx = document.getElementById("ratingPieChart").getContext("2d");
                    new Chart(ctx, {
                        type: 'pie',
                        data: {
                            labels: ['No Review', '1⭐', '2⭐', '3⭐', '4⭐', '5⭐'],
                            datasets: [{
                                data: data.d,
                                backgroundColor: [
                                    '#0d1b66', // dark blue for 0 reviews
                                    '#ff4c4c', // 1 star
                                    '#ffa500', // 2 stars
                                    '#ffd700', // 3 stars
                                    '#add8e6', // 4 stars light blue
                                    '#00b050'  // 5 stars green
                                ],
                                borderColor: '#fff',
                                borderWidth: 2
                            }]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false, // important for full width + container height
                            plugins: {
                                legend: { position: 'bottom', labels: { boxWidth: 12, padding: 8 } },
                                tooltip: { callbacks: { label: function (ctx) { return ctx.label + ': ' + ctx.raw; } } }
                            },
                            animation: { animateScale: true, animateRotate: true }
                        }
                    });
                });

        });
    </script>
</asp:Content>
