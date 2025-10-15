<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="CustomerReview.aspx.cs" Inherits="CustomerFeedbackSystem.CustomerReview" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Customer Feedback | Epitome Hotel</title>

    <!-- Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <!-- SweetAlert2 for Stylish Popup -->
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    <style>
        body {
            background: linear-gradient(135deg, #cfe2ff, #f8f9fa);
            min-height: 100vh;
            margin: 0;
            font-family: 'Poppins', sans-serif;
            overflow-x: hidden;
        }

        .page-container {
            position: relative;
            width: 95%;
            max-width: 1400px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.15);
            padding: 60px 80px;
            margin: 40px auto;
        }

        .hotel-logo {
            position: absolute;
            top: 40px;
            right: 45px;
            width: 170px;
            height: auto;
            object-fit: contain;
        }

        @media (max-width: 768px) {
            .page-container {
                padding: 30px 20px;
            }

            .hotel-logo {
                width: 90px;
                top: 10px;
                right: 15px;
            }
        }

        h3 {
            font-weight: 700;
            color: #007bff;
            text-align: center;
            margin-bottom: 40px;
        }

        .form-control {
            border-radius: 10px;
            padding: 12px 15px;
            font-size: 1rem;
        }

        .emoji-rating {
            display: flex;
            justify-content: center;
            gap: 20px;
            margin: 20px 0;
        }

        .emoji-rating span {
            font-size: 3.5rem;
            cursor: pointer;
            transition: transform 0.3s, filter 0.3s;
        }

        .emoji-rating span:hover {
            animation: bounce 0.6s;
            transform: scale(1.5);
        }

        .emoji-rating .selected {
            transform: scale(1.6);
            filter: drop-shadow(0 0 12px gold);
            animation: bounce 0.5s;
        }

        @keyframes bounce {
            0%, 20%, 50%, 80%, 100% { transform: translateY(0); }
            40% { transform: translateY(-12px); }
            60% { transform: translateY(-6px); }
        }

        .btn-submit {
            background: #007bff;
            color: white;
            font-weight: 600;
            padding: 16px;
            border-radius: 12px;
            border: none;
            transition: 0.3s;
            width: 100%;
            font-size: 1.15rem;
            letter-spacing: 0.5px;
        }

        .btn-submit:hover {
            background: #0056b3;
        }

        .validation-summary {
            color: red;
            font-weight: 500;
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">
        <div class="page-container">
            <!-- Hotel Logo -->
            <img src="/Image/EpitomeLogo.png" alt="Company Logo" class="hotel-logo" />

            <h3>Customer Feedback Form</h3>

            <div class="row g-4">

                <!-- Full Name -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Full Name *</label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="Enter your full name"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvFullName" runat="server" ControlToValidate="txtFullName"
                        ErrorMessage="Full name is required." ForeColor="Red" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revFullName" runat="server" ControlToValidate="txtFullName"
                        ValidationExpression="^[A-Za-z\s]+$"
                        ErrorMessage="Full name must contain only letters." ForeColor="Red" Display="Dynamic" />
                </div>

                <!-- Email -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" placeholder="Enter your email"></asp:TextBox>
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                        ValidationExpression="^[\w\.-]+@[a-zA-Z\d\.-]+\.[a-zA-Z]{2,6}$"
                        ErrorMessage="Invalid email format." ForeColor="Red" Display="Dynamic" />
                </div>

                <!-- Mobile -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Mobile Number</label>
                    <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control" placeholder="Enter your mobile number"></asp:TextBox>
                    <asp:RegularExpressionValidator ID="revMobile" runat="server" ControlToValidate="txtMobile"
                        ValidationExpression="^[0-9]{6,15}$"
                        ErrorMessage="Invalid mobile number. Only digits allowed (6–15 digits)." ForeColor="Red" Display="Dynamic" />
                </div>

                <!-- Country -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Country *</label>
                    <asp:TextBox ID="txtCountry" runat="server" CssClass="form-control" placeholder="Enter your country"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvCountry" runat="server" ControlToValidate="txtCountry"
                        ErrorMessage="Country is required." ForeColor="Red" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revCountry" runat="server" ControlToValidate="txtCountry"
                        ValidationExpression="^[A-Za-z\s]+$"
                        ErrorMessage="Country must contain only letters." ForeColor="Red" Display="Dynamic" />
                </div>

                <!-- Rating -->
                <div class="col-12 text-center mt-4">
                    <label class="form-label fw-semibold">Your Rating *</label>
                    <div id="ratingEmojis" class="emoji-rating">
                        <span data-value="1">😡</span>
                        <span data-value="2">😞</span>
                        <span data-value="3">😐</span>
                        <span data-value="4">😊</span>
                        <span data-value="5">😍</span>
                    </div>
                    <asp:HiddenField ID="hfRating" runat="server" />
                    <asp:CustomValidator ID="cvRating" runat="server"
                        ErrorMessage="Please select a rating."
                        ForeColor="Red" Display="Dynamic"
                        ClientValidationFunction="validateRating" />
                </div>

                <!-- Comments -->
                <div class="col-12">
                    <label class="form-label fw-semibold">Comments *</label>
                    <asp:TextBox ID="txtComments" runat="server" CssClass="form-control"
                        TextMode="MultiLine" Rows="5" placeholder="Write your feedback here..."></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvComments" runat="server" ControlToValidate="txtComments"
                        ErrorMessage="Comments are required." ForeColor="Red" Display="Dynamic" />
                </div>

                <!-- Submit -->
                <div class="col-12 mt-3">
                    <asp:Button ID="btnSubmit" runat="server" CssClass="btn-submit" Text="Submit Feedback" OnClick="btnSubmit_Click" />
                </div>
            </div>
        </div>
    </form>

    <script>
        // Emoji Rating Logic
        const emojis = document.querySelectorAll('#ratingEmojis span');
        const hfRating = document.getElementById('<%= hfRating.ClientID %>');

        emojis.forEach(emoji => {
            emoji.addEventListener('click', () => {
                emojis.forEach(e => e.classList.remove('selected'));
                emoji.classList.add('selected');
                hfRating.value = emoji.getAttribute('data-value');
            });
        });

        // Custom Rating Validator
        function validateRating(sender, args) {
            args.IsValid = hfRating.value !== "";
        }
    </script>

    <!-- SweetAlert Popup Trigger -->
    <script type="text/javascript">
        function showSuccessPopup() {
            Swal.fire({
                icon: 'success',
                title: 'Thank You!',
                text: 'Your feedback has been successfully submitted.',
                showConfirmButton: false,
                timer: 3000,
                background: '#f8f9fa',
                color: '#000',
                timerProgressBar: true
            });
        }
    </script>
</body>
</html>
