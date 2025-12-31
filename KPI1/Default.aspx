<%@ Page Title="Home Page" Language="VB" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.vb" Inherits="KPI1._Default" %>

<%@ Import Namespace="System.Web.Services" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

         <style>
        .sortable-header .sort-arrows { opacity: 0; transition: opacity 0.2s; display:inline-block; }
        .sortable-header:hover .sort-arrows { opacity: 1; }
        .arrow-icon { background: none; border: none; font-size: 14px; margin-left: 3px; cursor: pointer; color: #2196F3; padding:0 2px; }
        .sort-indicator { font-weight:bold; color:darkorange; margin-left:3px; }
        .modal {
            display: none;
            position: fixed;
            top: 50%;
            left: 50%;
            width: auto;
            height: 500px;
            overflow-y: auto;
            background-color: #fff;
            transform: translate(-50%, -50%);
            border-radius: 12px;
            padding: 20px; 
            box-shadow: 0 5px 15px rgba(0,0,0,0.3);
            z-index: 1000;
        }
        .close-btn { float: right; font-size: 20px; font-weight: bold; cursor: pointer; }
        .error-span { 
            color: red; 
            font-size: 12px; 
            margin-left: 10px; 
            display:none;
            visibility:hidden;
            font-weight: bold;
        }
        .error-span.show {
            display: inline;
            visibility: visible;
        }
        .toggle-switch { position: relative; display: inline-block; width: 40px; height: 20px; }
        .toggle-switch input { opacity: 0; width: 0; height: 0; }
        .slider {
            position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0;
            background-color: #ccc; transition: .4s; border-radius: 20px;
        }
        .toggle-switch input:checked + .slider { background-color: #2196F3; }
        .slider:before {
            position: absolute; content: ""; height: 16px; width: 16px; left: 2px; bottom: 2px;
            background-color: white; transition: .4s; border-radius: 50%;
        }
        .toggle-switch input:checked + .slider:before { transform: translateX(20px); }
        .btn-add, .btn-edit{ padding: 6px 12px; border: none; border-radius: 4px; color: white; cursor: pointer;     display: inline-block; margin:0 auto; }
        .btn-add { background-color: #4CAF50; }
        .btn-edit { background-color: #2196F3; }
        table { width: 100%; border-collapse: collapse; }
        table td, table th { padding: 8px; border: 1px solid #ccc; }
        .grid-style {
            border-collapse: collapse;
            width: 100%;
        }
        .btn-add {background-color: #4CAF50;}
        .grid-style td, .grid-style th {
            border: 1px solid #ddd;
            padding: 8px;
            text-align: center; /* Center-align content for better appearance */
        }
        .grid-style th {
            background-color: #f2f2f2;
            position: sticky;
            top: 0;
            z-index: 10;
            border-bottom: 1px solid #ccc;
        }
        .modal input[type="text"], .modal textarea {
            width: 520px; max-width: none !important; box-sizing: border-box;
        }
        .grid-container {
            max-height: 650px; /* or whatever scroll height you want */
            overflow-y: auto;
            border: 1px solid #ccc;
        }
        .grid-container table {
            border-collapse: collapse;
            width: 100%;
        }
        .grid-container th {
            position: sticky;
            top: 0;
            background-color: #ddd;
            z-index: 10;
            border-bottom: 1px solid #ccc;
        }
        .error-msg {
        display: none;
        color: #b00020;
        margin-top: 4px;
        font-size: 12px;
        }
        .field-invalid {
        border-color: #ff0000;
        box-shadow: 0 0 0 2px rgba(176, 0, 32, 0.15);
  }
    .controls {
      margin-bottom: 20px;
    }
    .result {
      margin-top: 20px;
      padding: 15px;
      border: 1px solid #ccc;
      border-radius: 8px;
      background: #f9f9f9;
      max-width: 400px;
    }
         .zone {
      font-weight: bold;
      color: #2a4d9b;
      margin-bottom: 8px;
    }
    select, input, button {
      margin: 5px;
      padding: 5px;
    }
    #timezone {
      width: 300px;
    }
    #searchInput {
      width: 300px;
      padding: 8px;
      margin-bottom: 10px;
      border: 1px solid #ddd;
      border-radius: 4px;
    }
    option {
      padding: 4px;
    }
     /* validation css*/
     .form-input {
    width: 500px;
    padding: 8px;
    border: 1px solid #ccc;
    border-radius: 4px;
    font-size: 14px;
    box-sizing: border-box;
}
.form-input:focus {
    border-color: #2196F3;
    outline: none;
}
.form-input.invalid { 
    border-color: #e74c3c;
    box-shadow: 0 0 0 2px rgba(231, 76, 54, 0.1);
}
.error-msg {
    color: #e74c3c;
    font-size: 12px;
    margin-top: 4px;
    display: none;
}
.field-invalid {
    border-color: #e74c3c;
    box-shadow: 0 0 0 2px rgba(231, 76, 54, 0.1);
}

.form-row {
    display: flex;
    gap: 20px; /* Space between two columns */
    margin-bottom: 15px;
}

.form-col {
    flex: 1; /* Equal width */
    min-width: 300px;
}

.form-label {
    display: block;
    margin-bottom: 5px;
    font-weight: bold;
    color: #333;
}
.form-container {
    background-color: #f5f5f5;
    padding: 20px;
    border-radius: 8px;
    box-shadow: 0 2px 5px rgba(0,0,0,0.1);
}

/* Make ALL field labels GREEN */

  #kpiModal td:first-child,#kpiModal td:nth-child(n){
      color: lightgrey !important;
      font-weight: bold;
  }


          .error-span {
              color: lightgray;
              /* ... */
          }

    </style>
    <div id="controls">
    <label for="searchInput">🔍 Select from List :</label><br />
    <input type="text" id="searchInput" placeholder="e.g., calcutta, New York, UTC" onclick="document.getElementById('timezone').style.display = 'block';"  />
    <label for="timezone"></label><br />
    <select id="timezone" size="10" style="width: 300px; height: 200px;"></select>
    <div>
      <label for="calendar">📅 Choose Date & Time:</label>
      <input type="datetime-local" id="calendar" />
      <button onclick="showTime()">Show Time</button>
      <button onclick="resetLive()">Reset to Live</button>
    </div>
  </div>
  <div id="result">
    <div class="zone">No time zone selected</div>
    <div id="timeDisplay"></div>
  </div>
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
    <script>
        const timeZones = Intl.supportedValuesOf("timeZone");
        const select = document.getElementById("timezone");
        const searchInput = document.getElementById("searchInput");
        const resultZone = document.querySelector(".zone");
        const timeDisplay = document.getElementById("timeDisplay");
        // Fill dropdown
        function populateList(zones) {
            select.innerHTML = "";
            zones.forEach(tz => {
                const opt = document.createElement("option");
                opt.value = tz;
                opt.textContent = tz;
                select.appendChild(opt);
            });
        }
        populateList(timeZones);
        // Preselect system timezone
        const systemTZ = Intl.DateTimeFormat().resolvedOptions().timeZone;
        select.value = systemTZ;
        // Initially hide dropdown
        select.style.display = 'none';
        select.style.position = 'absolute';
        select.style.width = '300px';
        select.style.marginTop = '2px';
        select.style.maxHeight = '200px';
        select.style.overflowY = 'auto';
        select.style.border = '1px solid #aaa';
        select.style.backgroundColor = 'white';
        select.style.zIndex = '100';
        // 🌟 CLICK ON SEARCH → SHOW DROPDOWN
        searchInput.addEventListener('click', function () {
            select.style.display = 'block';
            // Ensure it's in sync with current filter
            filterDropdown();
        });
        // Optional: also show on focus (for keyboard users)
        searchInput.addEventListener('focus', function () {
            select.style.display = 'block';
            filterDropdown();
        });
        // Hide dropdown when clicking outside
        document.addEventListener('click', function (e) {
            if (e.target !== searchInput && !select.contains(e.target)) {
                select.style.display = 'none';
            }
        });
        // Filter dropdown as you type
        searchInput.addEventListener('input', function () {
            filterDropdown();
            select.style.display = 'block'; // Keep it open while typing
        });
        function filterDropdown() {
            const query = searchInput.value.toLowerCase();
            const filtered = timeZones.filter(tz => tz.toLowerCase().includes(query));
            populateList(filtered);
            // Restore selection if possible
            if (select.querySelector(`option[value="${select.value}"]`)) {
                select.value = select.value;
            } else if (filtered.length > 0) {
                select.value = filtered[0];
            }
            updateClock(); // Update display
        }
        // Select timezone from dropdown
        select.addEventListener('change', function () {
            searchInput.value = select.value;
            select.style.display = 'none';
            updateClock();
        });
        // Clock control
        let useCustomDate = false;
        let customDate = null;
        let liveInterval;
        function updateClock() {
            const tz = select.value || searchInput.value;
            if (!tz) return;
            const now = useCustomDate ? new Date(customDate) : new Date();
            const timeStr = now.toLocaleString("en-US", {
                timeZone: tz,
                hour12: true,
                year: "numeric",
                month: "short",
                day: "numeric",
                hour: "2-digit",
                minute: "2-digit",
                second: "2-digit",
            });
            resultZone.textContent = tz;
            timeDisplay.textContent = timeStr;
        }
        // Show custom date/time
        function showTime() {
            const calendar = document.getElementById("calendar");
            if (calendar.value) {
                useCustomDate = true;
                customDate = calendar.value;
                clearInterval(liveInterval);
                updateClock();
            }
        }
        // Reset to live time
        function resetLive() {
            useCustomDate = false;
            customDate = null;
            clearInterval(liveInterval);
            liveInterval = setInterval(updateClock, 1000);
            updateClock();
        }
        // Initial display
        resetLive();
        // Update on selection change
        select.addEventListener("change", updateClock);




        let lblKPIError = null;
               function showPopup() {
            document.getElementById('kpiModal').style.display = 'block';
            // Clear all field errors when opening modal
            var errorLabels = document.querySelectorAll('.error-msg');
            errorLabels.forEach(function (label) {
                label.style.display = 'none';
            });
            var invalidFields = document.querySelectorAll('.field-invalid');
            invalidFields.forEach(function (field) {
                field.classList.remove('field-invalid');
            });
        }
        function hidePopup() {
            document.getElementById('kpiModal').style.display = 'none';
            document.getElementById("<%= lblOrderError.ClientID %>").style.display = "none";
            document.getElementById("<%= lblDuplicateMetricKPIError.ClientID %>").style.display = "none";
            document.getElementById("<%= lblKPIError.ClientID %>").style.display = "none";
        }

        let inputField = null;
        let isCheckingKPI = false;

        function showElement(element) {
            if (element) {
                element.classList.add('show');
            }
        }
        function hideElement(element) {
            if (element) {
                element.classList.remove('show');
            }
        }
        function debounce(func, delay) {
            let timer;
            return function () {
                clearTimeout(timer);
                timer = setTimeout(() => {
                    func.apply(this, arguments);
                }, delay);
            };
        }
        function createKPIErrorLabel() {
            const inputField = document.getElementById('<%=txtKPIID.ClientID%>');
            if (!inputField) {
                console.error("Cannot create error label: Input field not found");
                return null;
            }
            const errorSpan = document.createElement('span');
            errorSpan.id = 'dynamicKPIError';
            errorSpan.className = 'error-span';
            errorSpan.innerText = "KPI ID already exists";
            inputField.parentNode.appendChild(errorSpan);
            console.log("Dynamic error label created");
            return errorSpan;
        }
        function checkKPIID() {
            if (isCheckingKPI) {
                return;
            }
            if (!inputField) {
                inputField = document.getElementById('<%=txtKPIID.ClientID%>');
            }
            if (!lblKPIError) {
                lblKPIError = document.getElementById('<%=lblKPIError.ClientID%>');
                if (!lblKPIError) {
                    lblKPIError = document.getElementById('dynamicKPIError') || createKPIErrorLabel();
                }
            }
            if (!inputField || !lblKPIError) {
                console.error("Input field or error label not found");
                return;
            }
            var kpiID = inputField.value.trim().replace(/\s{2,}/g, ' ');
            inputField.value = kpiID;
            if (kpiID === "") {
                hideElement(lblKPIError);
                return;
            }
            var isEdit = document.getElementById('<%=hfIsEdit.ClientID%>');
            var originalKPIID = document.getElementById('<%=hfKPIID.ClientID%>');
            if (isEdit && originalKPIID && isEdit.value === "true" && kpiID === originalKPIID.value) {
                hideElement(lblKPIIDError);
                return;
            }
            isCheckingKPI = true;
            $.ajax({
                type: "POST",
                url: "Default.aspx/CheckKPIExists",
                data: JSON.stringify({ kpiID: kpiID }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                timeout: 10000,
                success: function (response) {
                    console.log("AJAX Response:", response);
                    if (response.d === true) {
                        lblKPIError.innerText = "KPI ID already exists";
                        showElement(lblKPIError);
                    } else {
                        hideElement(lblKPIError);
                    }
                    isCheckingKPI = false;
                },
                error: function (xhr, status, error) {
                    console.error("AJAX error:", xhr.status, xhr.responseText, error);
                    isCheckingKPI = false;
                }
            });
        }
        function validateBeforeSubmit() {
            if (!inputField) {
                inputField = document.getElementById('<%=lblKPIError.ClientID%>');
            }
            if (!lblKPIError) {
                lblKPIError = document.getElementById('<%=txtKPIID.ClientID%>');
                if (!lblKPIError) {
                    lblKPIError = document.getElementById('dynamicKPIError') || createKPIErrorLabel();
                }
            }
            if (!inputField || !lblKPIError) {
                console.error("Input field or error label not found during submission");
                return true; // Let it pass instead of blocking
            }
            var kpiID = inputField.value.trim().replace(/\s{2,}/g, ' ');
            inputField.value = kpiID;
            var isEdit = document.getElementById('<%=hfIsEdit.ClientID%>');
            var originalKPIID = document.getElementById('<%=hfKPIID.ClientID%>');
            if (isEdit && originalKPIID && isEdit.value === "true" && kpiID === originalKPIID.value) {
                hideElement(lblKPIError);
                return true;
            }
            if (lblKPIError.classList.contains('show')) {
                showElement(lblKPIError);
                return false;
            }
            let isValid = true;
            $.ajax({
                type: "POST",
                url: "Default.aspx/CheckKPIExists",
                data: JSON.stringify({ kpiID: kpiID }),
                contentType: "application/json; charset=utf-8",
                dataType: "json",
                async: false,
                success: function (response) {
                    if (response.d === true) {
                        lblKPIError.innerText = "KPI ID already exists";
                        showElement(lblKPIError);
                        isValid = false;
                    } else {
                        hideElement(lblKPIError);
                    }
                },
                error: function (xhr, status, error) {
                    console.warn("AJAX validation failed. Bypassing check and allowing submission.");
                    hideElement(lblKPIError); // Hide error if present
                    isValid = true; // Allow insert even on error
                }
            });
            return isValid;
        }
        $(document).ready(function () {
            console.log("Document ready, initializing KPI ID validation");
            inputField = document.getElementById('<%=txtKPIID.ClientID%>');
            lblKPIError = document.getElementById('<%=lblKPIError.ClientID%>');
            if (!lblKPIError) {
                lblKPIError = document.getElementById('dynamicKPIError') || createKPIErrorLabel();
            }
            console.log("Input field found:", inputField !== null);
            console.log("Error label found:", lblKPIError !== null);
            if (inputField && lblKPIError) {
                $(inputField).off('input.kpivalidation blur.kpivalidation');
                $(inputField).on('input.kpivalidation', debounce(checkKPIID, 500));
                $(inputField).on('blur.kpivalidation', checkKPIID);
                console.log("Event listeners attached for KPI ID validation");
            } else {
                console.error("Failed to initialize: Input or error label missing");
            }
            if (lblKPIError) {
                hideElement(lblKPIError);
            }
            var submitButton = document.getElementById('<%=btnSubmit.ClientID%>');
            if (submitButton) {
                $(submitButton).off('click.kpivalidation').on('click.kpivalidation', function (e) {
                    if (!validateBeforeSubmit()) {
                        e.preventDefault();
                        showPopup();
                        return false;
                    }
                });
            }
        });
        function showKPIError(message) {
            if (!lblKPIError) {
                lblKPIError = document.getElementById('<%=lblKPIError.ClientID%>');
                if (!lblKPIError) {
                    lblKPIError = document.getElementById('dynamicKPIError') || createKPIErrorLabel();
                }
            }
            if (lblKPIError) {
                lblKPIError.innerText = message || "KPI ID already exists";
                showElement(lblKPIError);
            }
        }
        function hideKPIError() {
            if (!lblKPIError) {
                lblKPIError = document.getElementById('<%=lblKPIError.ClientID%>');
                if (!lblKPIError) {
                    lblKPIError = document.getElementById('dynamicKPIError') || createKPIErrorLabel();
                }
            }
            if (lblKPIError) {
                hideElement(lblKPIError);
            }
        }
        var ORDER_LABEL_ID = '<%= lblOrderError.ClientID %>';
        var ORDER_INPUT_ID = '<%= txtOrder.ClientID %>';
        var METRIC_INPUT_ID = '<%= txtMetric.ClientID %>';
        var KPIID_INPUT_ID = '<%= txtKPIID.ClientID %>';
        function showFieldError(labelClientId, inputClientId, message) {
            var lbl = document.getElementById(labelClientId);
            var inp = document.getElementById(inputClientId);
            if (lbl) {
                lbl.innerText = message || '';
                lbl.style.display = message ? 'block' : 'none';
            }
            if (inp) {
                if (message) {
                    inp.classList.add('field-invalid');
                    if (document.activeElement !== inp) {
                        try { inp.focus(); } catch (e) { }
                    }
                    inp.scrollIntoView({ behavior: 'smooth', block: 'center' });
                } else {
                    inp.classList.remove('field-invalid');
                }
            }
        }
<%--        function validateOrderDynamic() {
            var orderEl = document.getElementById(ORDER_INPUT_ID);
            var metricEl = document.getElementById(METRIC_INPUT_ID);
            var kpiIdEl = document.getElementById(KPIID_INPUT_ID);
            var orderVal = orderEl ? orderEl.value.trim() : '';
            var metricVal = metricEl ? metricEl.value.trim() : '';
            var kpiIdVal = kpiIdEl ? kpiIdEl.value.trim() : '';
            if (!/^\d+$/.test(orderVal)) {
                showFieldError(ORDER_LABEL_ID, ORDER_INPUT_ID, 'Order number must be between 1 and 999, using only numerical digits.');
                return;
            }
            var n = parseInt(orderVal, 10);
            if (n < 1 || n > 999) {
                showFieldError(ORDER_LABEL_ID, ORDER_INPUT_ID, 'Order must be between 1 and 999.');
                return;
            }
            if (!metricVal) {
                showFieldError(ORDER_LABEL_ID, ORDER_INPUT_ID, '');
                return;
            }
            var payload = JSON.stringify({
                metric: metricVal,
                orderWithinSecton: n,
                originalKpiId: kpiIdVal
            });
            fetch('<%= ResolveUrl("Default.aspx/ValidateOrder") %>', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=utf-8' },
                body: payload,
                credentials: 'same-origin'
            })
                .then(function (r) { return r.json(); })
                .then(function (data) {
                    var result = (data && data.d) ? data.d : { isValid: true, message: '' };
                    if (!result.isValid) {
                        showFieldError(ORDER_LABEL_ID, ORDER_INPUT_ID, result.message || 'Invalid order.');
                    } else {
                        showFieldError(ORDER_LABEL_ID, ORDER_INPUT_ID, '');
                    }
                })
                .catch(function () {
                    showFieldError(ORDER_LABEL_ID, ORDER_INPUT_ID, '');
                });
        }
        document.addEventListener('DOMContentLoaded', function () {
            var orderEl = document.getElementById(ORDER_INPUT_ID);
            var metricEl = document.getElementById(METRIC_INPUT_ID);
            var kpiIdEl = document.getElementById(KPIID_INPUT_ID);
            if (orderEl) {
                orderEl.addEventListener('blur', validateOrderDynamic);
                orderEl.addEventListener('change', validateOrderDynamic);
                orderEl.addEventListener('keyup', function (e) {
                    if (e.key === 'Enter') return;
                    clearTimeout(orderEl.__t);
                    orderEl.__t = setTimeout(validateOrderDynamic, 300);
                });
            }
            if (metricEl) {
                metricEl.addEventListener('blur', validateOrderDynamic);
                metricEl.addEventListener('change', validateOrderDynamic);
            }
            if (kpiIdEl) {
                kpiIdEl.addEventListener('blur', validateOrderDynamic);
                kpiIdEl.addEventListener('change', validateOrderDynamic);
            }
        });--%>


        function validateField(input) {
            var value = input.value.trim();
            var fieldName = input.getAttribute('data-fieldname') || 'This field';

            // Handle dropdowns
            if (input.tagName === 'SELECT') {
                if (value === "" || value === " " || value === "NUll") {
                    value = "";
                }
            }

            // Find the NEXT element with class 'error-msg' (works with RequiredFieldValidator or manual <span>)
            var errorElement = null;
            var sibling = input.nextElementSibling;
            while (sibling) {
                if (sibling.classList && sibling.classList.contains('error-msg')) {
                    errorElement = sibling;
                    break;
                }
                sibling = sibling.nextElementSibling;
            }

            if (value === '') {
                input.classList.add('field-invalid');
                if (errorElement) {
                    errorElement.innerText = fieldName + ' is required';
                    errorElement.style.display = 'block';
                }
            } else {
                input.classList.remove('field-invalid');
                if (errorElement) {
                    errorElement.style.display = 'none';
                }
            }
        }

        function validateFormBeforeSubmit() {
            var isValid = true;
            var firstInvalidField = null;
            var fieldsToValidate = [
                document.getElementById('<%= txtMetric.ClientID %>'),
        document.getElementById('<%= txtKPIName.ClientID %>'),
        document.getElementById('<%= txtKPIID.ClientID %>'),
        document.getElementById('<%= txtShortDesc.ClientID %>'),
        document.getElementById('<%= txtOrder.ClientID %>'),
        document.getElementById('<%= txtImpact.ClientID %>'),
        document.getElementById('<%= txtNumerator.ClientID %>'),
        document.getElementById('<%= txtDenom.ClientID %>'),
        document.getElementById('<%= txtUnit.ClientID %>'),
        document.getElementById('<%= txtDatasource.ClientID %>'),
        document.getElementById('<%= ddlObjectiveSubjective.ClientID %>'),
        document.getElementById('<%= ddlFrequency.ClientID %>'),
        document.getElementById('<%= txtDatadelayinReportingPeriod.ClientID %>'),
        document.getElementById('<%= txtSection.ClientID %>'),
<%--        document.getElementById('<%= txtConstraints.ClientID %>'),--%>
        document.getElementById('<%= txtSubject_ME_Email.ClientID %>')
<%--                document.getElementById('<%= txtComments.ClientID %>')--%>
            ];

            fieldsToValidate.forEach(function (field) {
                if (field) {
                    validateField(field); // This will show red border + error message
                    if (field.classList.contains('field-invalid')) {
                        isValid = false;
                    }
                }
            });

            if (!isValid) {
                // Scroll to first invalid field for better UX
                var firstInvalid = document.querySelector('.field-invalid');
                if (firstInvalid) {
                    firstInvalid.scrollIntoView({ behavior: 'smooth', block: 'center' });
                    firstInvalid.focus();
                }
            }

            return isValid;
        }





        //function showFieldErrorForElement(inputElement) {
        //    var fieldName = inputElement.getAttribute('data-fieldname') || inputElement.name || 'This field';
        //    var errorMessage = fieldName + ' is required';

        //    // Find the next sibling element with class 'error-msg' or 'RequiredFieldValidator'
        //    var label = null;
        //    var nextSibling = inputElement.nextElementSibling;

        //    while (nextSibling) {
        //        if (nextSibling.classList && nextSibling.classList.contains('error-msg')) {
        //            label = nextSibling;
        //            break;
        //        }
        //        nextSibling = nextSibling.nextElementSibling;
        //    }

        //    // If no error span found, create one
        //    if (!label) {
        //        label = document.createElement('span');
        //        label.className = 'error-msg';
        //        label.style.display = 'block';
        //        label.innerText = errorMessage;

        //        // Insert after the input element
        //        inputElement.parentNode.insertBefore(label, inputElement.nextSibling);
        //    } else {
        //        label.style.display = 'block';
        //        label.innerText = errorMessage;
        //    }
        //}



        <%--function checkRequiredCloneFields() {
            // Focus on the KPI ID field to prompt the user to enter a new ID
            var kpiIdField = document.getElementById('<%=txtKPIID.ClientID%>');
            if (kpiIdField) {
                kpiIdField.focus();
            }
        }--%>

        function toggleBottomSubmit() {
            var submitBtn = document.getElementById('<%= btnSubmit.ClientID %>');
            var showBtn = document.getElementById('<%= hfShowBottomSubmit.ClientID %>').value === "true";
            if (submitBtn) {
                submitBtn.style.display = showBtn ? "block" : "none";
            }
        }
        window.onload = function () {
            toggleBottomSubmit();
        };

        // Client-Side CSV Export Function
        function exportTableToCSV(filename) {
            var csv = [];
            var table = document.getElementById('<%= GridView1.ClientID %>'); // Get the GridView table
        if (!table) {
            alert("Could not find the data table to export.");
            console.error("Table element not found for export.");
            return;
        }

        // Get all rows in the table (including header)
        var rows = table.querySelectorAll("tr");

        for (var i = 0; i < rows.length; i++) {
            var row = [], cols = rows[i].querySelectorAll("td, th"); // Get cells (data & header)

            for (var j = 1; j < cols.length; j++) {
                // Get cell text and clean it for CSV
                // Handle potential commas, quotes, newlines within cell data
                let cellData = cols[j].innerText !== undefined ? cols[j].innerText : cols[j].textContent;
                // Escape double quotes by doubling them
                cellData = cellData.replace(/"/g, '""');
                // If data contains comma, newline, or quote, enclose it in double quotes
                if (cellData.indexOf(',') >= 0 || cellData.indexOf('\n') >= 0 || cellData.indexOf('"') >= 0) {
                    cellData = '"' + cellData + '"';
                }
                row.push(cellData);

            }

            csv.push(row.join(",")); // Join cells with comma
        }

        // Create CSV string
        var csvString = csv.join("\n");
        // Add UTF-8 BOM for better Excel compatibility
        var BOM = "\uFEFF";

        // Create a Blob and trigger download
        var blob = new Blob([BOM + csvString], { type: 'text/csv;charset=utf-8;' });
        if (navigator.msSaveBlob) { // For IE
            navigator.msSaveBlob(blob, filename);
        } else {
            var link = document.createElement("a");
            if (link.download !== undefined) { // Feature detection
                // Create a link and trigger download
                var url = URL.createObjectURL(blob);
                link.setAttribute("href", url);
                link.setAttribute("download", filename);
                link.style.visibility = 'hidden';
                document.body.appendChild(link);
                link.click();
                document.body.removeChild(link);
                 //Dim result As String = val.Trim()
                 //      result = result.Replace("↑", "").Replace("↓", "").Replace("▲", "").Replace("▼", "")
               

            } else {
                // Fallback: Open in new window (less ideal)
                alert("Your browser might not support direct downloads. The CSV data will open in a new tab. Please copy and save it.");
                window.open(URL.createObjectURL(blob));
            }
        }
    }

     

        
    </script>
    <div id="kpiModal" class="modal">
        <span class="close-btn" onclick="hidePopup()">×</span>

        <h3><asp:Label ID="lblFormTitle" runat="server" Text="Add KPI" /></h3>
        <asp:HiddenField ID="hfShowBottomSubmit" runat="server" Value="true" />
        <div id="topSaveContainer" runat="server" visible="false" style="text-align: center; margin: 20px 0;">
    <asp:Button ID="btnTopSave" runat="server" Text="Submit" CssClass="btn-add" OnClick="btnSubmit_Click" />
</div>
        <table>
            <!-- Metric -->
            <tr>
                <td>Metric:</td>
                <td>
                    <asp:TextBox ID="txtMetric" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="Metric" />
                    <%--<span id="txtMetricError" class="error-msg"></span>--%>
                    <asp:RequiredFieldValidator ID="rfvMetric" runat="server" ControlToValidate="txtMetric" ErrorMessage="KPI Metric is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
               

                </td>
            
  
            <!-- Name -->
            
                <td>Name:</td>
                <td>
                    <asp:TextBox ID="txtKPIName" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="KPI Name" data-errorid="<%= txtKPIName.ClientID %>"/>
                    <asp:RequiredFieldValidator ID="rfvKPIName" runat="server" ControlToValidate="txtKPIName" ErrorMessage="KPI Name is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                    <asp:Label ID="lblDuplicateMetricKPIError" runat="server" ForeColor="Red" Style="color: red;font-size: 12px; margin-top:5px;display:block;" />
                </td>
            </tr> 
            <!-- KPI ID -->
            <tr>
                <td>KPI ID:</td>
                <td>
                    <asp:TextBox ID="txtKPIID" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="KPI ID" />
                    <asp:RequiredFieldValidator ID="rfvKPIID" runat="server" ControlToValidate="txtKPIID" ErrorMessage="KPI ID is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                    <asp:Label ID="lblKPIError" runat="server" CssClass="error-span" Text="KPI ID already exists" ForeColor="Red" Visible="false" />
                </td>
 
                <!-- Order -->
                
                    <td>Order:</td>
                    <td>
                        <asp:TextBox ID="txtOrder" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="Order" />
                        <asp:Label ID="lblOrderError" runat="server" CssClass="error-msg" Text="" />
                    </td>
                </tr>

                <!-- Unit -->
                     <tr>
                         <td>Unit:</td>
                         <td>
                             <asp:TextBox ID="txtUnit" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="Unit" />
                             <asp:RequiredFieldValidator ID="rfvunit" runat="server" ControlToValidate="txtUnit" ErrorMessage="KPI Unit is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                         </td>
                     

                     <!-- Datasource -->
                   
                         <td>Datasource:</td>
                         <td>
                             <asp:TextBox ID="txtDatasource" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="Datasource" />
                             <asp:RequiredFieldValidator ID="rfvDataSource" runat="server" ControlToValidate="txtDatasource" ErrorMessage="KPI Datasource is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                         </td>
                     </tr>

                       <!-- Subject_ME_Email -->
                         <tr>
                             <td>Subject_ME_Email:</td>
                             <td>
                                 <asp:TextBox ID="txtSubject_ME_Email" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="Subject ME Email" />
                                 <span id="txtSubject_ME_EmailError" class="error-msg"></span>
                             </td>
                         

                    <!-- Data delay in Reporting Period -->
                        
                             <td>Data delay in Reporting Period:</td>
                             <td>
                                 <asp:TextBox ID="txtDatadelayinReportingPeriod" runat="server" onblur="validateField(this)" data-fieldname="Data Delay in Reporting Period" />
                                 <asp:RequiredFieldValidator ID="rfvDataDelay" runat="server" ControlToValidate="txtDatadelayinReportingPeriod" ErrorMessage="Data delay is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                             </td>
                         </tr>
                 <!-- KPI_Section -->
                    <tr>
                        <td>KPI_Section:</td>
                        <td>
                            <asp:TextBox ID="txtSection" runat="server" CssClass="form-input" onblur="validateField(this)" data-fieldname="KPI Section" />
                            <span id="txtSectionError" class="error-msg"></span>
                        </td>
                    
                  <!-- Objective/Subjective -->
                     
                         <td>Objective/Subjective:</td>
                         <td>
                             <asp:DropDownList ID="ddlObjectiveSubjective" runat="server" CssClass="custom-dropdown" onblur="validateField(this)" data-fieldname="Objective/Subjective">
                                 <asp:ListItem Value="NUll" Text="-- Select --" Selected="True"></asp:ListItem>
                                 <asp:ListItem Value="Objective" Text="Objective"></asp:ListItem>
                                 <asp:ListItem Value="Subjective" Text="Subjective"></asp:ListItem>
                             </asp:DropDownList>
                             <asp:RequiredFieldValidator ID="rfvObjSub" runat="server" ControlToValidate="ddlObjectiveSubjective" ErrorMessage="Please select Objective/Subjective" ForeColor="Red" Display="Dynamic" CssClass="error-msg" InitialValue="NUll" />
                         </td>
                     </tr>


             <!-- Frequency -->
                     <tr>
                         <td>Frequency:</td>
                         <td>
                             <asp:DropDownList ID="ddlFrequency" runat="server" CssClass="custom-dropdown" onblur="validateField(this)" data-fieldname="Frequency">
                                 <asp:ListItem Value=" " Text="-- Select --" Selected="True"></asp:ListItem>
                                 <asp:ListItem Value="Daily" Text="Daily"></asp:ListItem>
                                 <asp:ListItem Value="Weekly" Text="Weekly"></asp:ListItem>
                                 <asp:ListItem Value="Monthly" Text="Monthly"></asp:ListItem>
                                 <asp:ListItem Value="Quaterly" Text="Quarterly"></asp:ListItem>
                                 <asp:ListItem Value="Halfyearly" Text="Halfyearly"></asp:ListItem>
                                 <asp:ListItem Value="Annaully" Text="Annually"></asp:ListItem>
                             </asp:DropDownList>
                             <asp:RequiredFieldValidator ID="rfvFrequency" runat="server" ControlToValidate="ddlFrequency" ErrorMessage="Please select Frequency" ForeColor="Red" Display="Dynamic" CssClass="error-msg" InitialValue=" " />
                         </td>
                     


            <!-- Short Desc -->
            
                <td>Short Desc:</td>
                <td>
                    <asp:TextBox ID="txtShortDesc" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-input" onblur="validateField(this)" data-fieldname="Short Description" />
                    <asp:RequiredFieldValidator ID="rfvShortDesc" runat="server" ControlToValidate="txtShortDesc" ErrorMessage="Short Description is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                </td>
            </tr>

            
            <!-- Impact -->
            <tr>
                <td>Impact:</td>
                <td>
                    <asp:TextBox ID="txtImpact" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-input" onblur="validateField(this)" data-fieldname="Impact" />
                    <asp:RequiredFieldValidator ID="rfvImpact" runat="server" ControlToValidate="txtImpact" ErrorMessage="KPI Impact is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                </td>
            

            <!-- Numerator -->
           
                <td>Numerator:</td>
                <td>
                    <asp:TextBox ID="txtNumerator" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-input" onblur="validateField(this)" data-fieldname="Numerator" />
                    <asp:RequiredFieldValidator ID="rfvNumer" runat="server" ControlToValidate="txtNumerator" ErrorMessage="KPI Numerator is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                </td>
            </tr>

            <!-- Denominator -->
            <tr>
                <td>Denominator:</td>
                <td>
                    <asp:TextBox ID="txtDenom" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-input" onblur="validateField(this)" data-fieldname="Denominator" />
                    <asp:RequiredFieldValidator ID="rfvDenom" runat="server" ControlToValidate="txtDenom" ErrorMessage="KPI Denominator is required" ForeColor="Red" Display="Dynamic" CssClass="error-msg" />
                </td>
            

           
            
            <!-- Constraints -->
            
                <td>Constraints:</td>
                <td>
                    <asp:TextBox ID="txtConstraints" runat="server" TextMode="MultiLine" Rows="3"  />
                    <span id="txtConstraintsError" class="error-msg"></span>
                </td>
            </tr>

           
           
            <!-- Comments -->
            <tr>
                <td>Comments:</td>
                <td>
                    <asp:TextBox ID="txtComments" runat="server" TextMode="MultiLine" Rows="3" Columns="50" placeholder=" comments..." />
                    <span id="txtCommentsError" class="error-msg"></span>
                </td>
            </tr>

           
           
            <!-- Active -->
            <tr>
                <td>Active:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkActive" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            

            <!-- FLAGs -->
            
                <td>FLAG_DIVISINAL:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagDivisinal" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            </tr>


            <tr>
                <td>FLAG_VENDOR:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagVendor" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            
            
                <td>FLAG_ENGAGEMENTID:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagEngagement" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            </tr>
            
            
            <tr>
                <td>FLAG_CONTRACTID:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagContract" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            
                <td>FLAG_COSTCENTRE:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagCostcentre" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            </tr>


            <tr>
                <td>FLAG_DEUBALvl4:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagDeuballvl4" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            
                <td>FLAG_HRID:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagHRID" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            </tr>


            <tr>
                <td>FLAG_REQUESTID:</td>
                <td>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkFlagRequest" runat="server" />
                        <span class="slider"></span>
                    </label>
                </td>
            </tr>

            <!-- Submit Button -->
            <tr>
                <td colspan="2" style="text-align:center;">
                    <asp:Button ID="btnSubmit" runat="server" Text="Submit" OnClick="btnSubmit_Click" CssClass="btn-add" ValidationGroup="AddEditGroup" OnClientClick="return validateFormBeforeSubmit();" />
                </td>
                </tr>
            
      
               
              
            
        </table>
        <asp:HiddenField ID="hfIsEdit" runat="server" />
        <asp:HiddenField ID="hfKPIID" runat="server" />
    </div>
    <asp:SqlDataSource ID="SqlDataSource1" runat="server"
        ConnectionString="<%$ ConnectionStrings:MyDbConnection %>"
        SelectCommand="dbo.GetAllKPITable"
        SelectCommandType="StoredProcedure"
        InsertCommand="dbo.InsertKPI"
        InsertCommandType="StoredProcedure"
        UpdateCommand="dbo.UpdateKPIByID"
        UpdateCommandType="StoredProcedure">
        <SelectParameters>
        <asp:Parameter Name="Status" Type="String" DefaultValue="Y" />
        <asp:Parameter Name="SortColumn" Type="String" DefaultValue="KPI or Standalone Metric" />
        <asp:Parameter Name="SortDirection" Type="String" DefaultValue="ASC" />
        </SelectParameters>
        <InsertParameters>
            <asp:Parameter Name="KPI_ID" />
            <asp:Parameter Name="KPI_or_Standalone_Metric" />
            <asp:Parameter Name="KPI_Name" />
            <asp:Parameter Name="KPI_Short_Description" />
            <asp:Parameter Name="KPI_Impact" />
            <asp:Parameter Name="Numerator_Description" />
            <asp:Parameter Name="Denominator_Description" />
            <asp:Parameter Name="Unit" />
            <asp:Parameter Name="Datasource" />
            <asp:Parameter Name="OrderWithinSecton" />
            <asp:Parameter Name="KPI_Section" />
            <asp:Parameter Name="Constraints" />
            <asp:Parameter Name="Subject_ME_Email" />
            <asp:Parameter Name="Objective_Subjective" />
            <asp:Parameter Name="Comments" />
            <asp:Parameter Name="Frequency" />
            <asp:Parameter Name="Data_delay_in_Reporting_Period" />
            <asp:Parameter Name="Active" />
            <asp:Parameter Name="FLAG_DIVISINAL" />
            <asp:Parameter Name="FLAG_VENDOR" />
            <asp:Parameter Name="FLAG_ENGAGEMENTID" />
            <asp:Parameter Name="FLAG_CONTRACTID" />
            <asp:Parameter Name="FLAG_COSTCENTRE" />
            <asp:Parameter Name="FLAG_DEUBALvl4" />
            <asp:Parameter Name="FLAG_HRID" />
            <asp:Parameter Name="FLAG_REQUESTID" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="OriginalKPIID" Type="String" />
            <asp:Parameter Name="KPI_ID" />
            <asp:Parameter Name="KPI_or_Standalone_Metric" />
            <asp:Parameter Name="KPI_Name" />
            <asp:Parameter Name="KPI_Short_Description" />
            <asp:Parameter Name="KPI_Impact" />
            <asp:Parameter Name="Numerator_Description" />
            <asp:Parameter Name="Denominator_Description" />
            <asp:Parameter Name="Unit" />
            <asp:Parameter Name="Datasource" />
            <asp:Parameter Name="OrderWithinSecton" />
            <asp:Parameter Name="KPI_Section" />
            <asp:Parameter Name="Constraints" />
            <asp:Parameter Name="Subject_ME_Email" />
            <asp:Parameter Name="Objective_Subjective" />
            <asp:Parameter Name="Comments" />
             <asp:Parameter Name="Frequency" />
            <asp:Parameter Name="Data_delay_in_Reporting_Period" />
            <asp:Parameter Name="Active" />
            <asp:Parameter Name="FLAG_DIVISINAL" />
            <asp:Parameter Name="FLAG_VENDOR" />
            <asp:Parameter Name="FLAG_ENGAGEMENTID" />
            <asp:Parameter Name="FLAG_CONTRACTID" />
            <asp:Parameter Name="FLAG_COSTCENTRE" />
            <asp:Parameter Name="FLAG_DEUBALvl4" />
            <asp:Parameter Name="FLAG_HRID" />
            <asp:Parameter Name="FLAG_REQUESTID" />
        </UpdateParameters>
    </asp:SqlDataSource>
    <div class="grid-container">
      <!-- ===== KPI Name Multi-Select Filter Panel ===== -->
<div style="background-color: #f5f5f5; padding: 8px; margin-bottom: 10px; border: 1px solid #ddd; border-radius: 6px; display: flex; align-items: center; gap: 10px;">
    <label for="kpiFilterLabel" style="font-weight: bold;">KPI Name:</label>
    <div class="dropdown-container" style="position: relative; display: inline-block;">
        <button id="kpiDropdownButton" type="button" style="padding: 4px 8px; border: 1px solid #ccc; border-radius: 4px; background: white; cursor: pointer; min-width: 200px; text-align: left;">
            — All —
        </button>
        <div id="kpiDropdownMenu" style="display: none; position: absolute; top: 100%; left: 0; width: 100%; max-height: 200px; overflow-y: auto; background: white; border: 1px solid #ccc; border-top: none; z-index: 1000; box-shadow: 0 2px 5px rgba(0,0,0,0.2);">
            <input type="text" id="kpiSearchBox" placeholder="Search..." style="width: 100%; padding: 8px; border: 1px solid #ddd; border-bottom: 1px solid #eee; margin-bottom: 5px;" />
            <div id="kpiCheckboxList" style="padding: 5px;">
                <!-- Checkboxes will be populated here by JavaScript -->
            </div>
        </div>
    </div>
</div>
    <div style="margin-bottom:18px;">
    <span id="toggleLabel" runat="server" style="font-weight:bold;">Active</span>
    <label class="toggle-switch" style="vertical-align:middle;margin:0 10px;">
        <asp:CheckBox ID="chkShowActive" runat="server" AutoPostBack="true" OnCheckedChanged="chkShowActive_CheckedChanged" />
        <span class="slider"></span>
    </label>
      <div style=" text-align:left;margin-bottom: 10px;">
          <!-- Export Button -->
         <div style=" text-align:left;margin-bottom: 10px;">
    <!-- Export Button -->
    <button type="button" id="btnExportCSV" onclick="exportTableToCSV('KPIs_<%= DateTime.Now.ToString("yyyyMMdd_HHmmss") %>.csv')" class="btn-add" style="margin-right: 10px;">Export to CSV</button>
            </div>
</div> 
    <asp:GridView ID="GridView1" runat="server" AutoGenerateColumns="False" DataSourceID="SqlDataSource1" CssClass="grid-style" OnRowCommand="GridView1_RowCommand"
    OnRowCreated="GridView1_RowCreated" DataKeyNames="KPI ID">
    <Columns>
        <asp:TemplateField>
            <HeaderTemplate>
                <asp:Button ID="btnAddKPI" runat="server" Text="+ Add KPI" CssClass="btn-add" OnClick="btnAddKPI_Click" CausesValidation="False"/>
            </HeaderTemplate>
            <ItemTemplate>
    <asp:Button ID="btnEdit" runat="server" Text="Edit"
        CommandName="EditKPI"
        CommandArgument='<%# Container.DataItemIndex %>'
        CssClass="btn-edit" CausesValidation="False"/>
            <asp:Button ID="btnClone" runat="server" Text="Clone"  CommandName="CloneKPI"
            CommandArgument='<%# Container.DataItemIndex %>' CssClass="btn-add"  CausesValidation="False" />
  </ItemTemplate>
        </asp:TemplateField>
    <asp:TemplateField HeaderText="Metric" SortExpression="KPI or Standalone Metric"> 
        <HeaderTemplate>
            <div class="sortable-header">
                Metric
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpMetric" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI or Standalone Metric|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownMetric" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI or Standalone Metric|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortMetric" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("KPI or Standalone Metric") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="KPI Name" SortExpression="KPI Name">
        <HeaderTemplate>
            <div class="sortable-header">
                KPI Name
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpKPIName" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI Name|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownKPIName" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI Name|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortKPIName" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("KPI Name") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="KPI ID" SortExpression="KPI ID">
        <HeaderTemplate>
            <div class="sortable-header">
                KPI ID
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpKPIID" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI ID|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownKPIID" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI ID|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortKPIID" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("KPI ID") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="Short Description" SortExpression="KPI Short Description">
        <HeaderTemplate>
            <div class="sortable-header">
                Short Description
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpShortDesc" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI Short Description|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownShortDesc" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI Short Description|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortShortDesc" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("KPI Short Description") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="Impact" SortExpression="KPI Impact">
        <HeaderTemplate>
            <div class="sortable-header">
                Impact
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpImpact" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI Impact|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownImpact" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="KPI Impact|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortImpact" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("KPI Impact") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="Numerator" SortExpression="Numerator Description">
        <HeaderTemplate>
            <div class="sortable-header">
                Numerator
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpNum" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Numerator Description|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownNum" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Numerator Description|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortNum" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("Numerator Description") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="Denominator" SortExpression="Denominator Description">
        <HeaderTemplate>
            <div class="sortable-header">
                Denominator
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpDen" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Denominator Description|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownDen" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Denominator Description|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortDen" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("Denominator Description") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="Unit" SortExpression="Unit">
        <HeaderTemplate>
            <div class="sortable-header">
                Unit
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpUnit" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Unit|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownUnit" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Unit|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortUnit" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("Unit") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="Datasource" SortExpression="Datasource">
        <HeaderTemplate>
            <div class="sortable-header">
                Datasource
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpDS" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Datasource|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownDS" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Datasource|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortDS" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# Eval("Datasource") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="Order" SortExpression="OrderWithinSecton">
    <HeaderTemplate>
        <div class="sortable-header">
            Order
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpOrder" runat="server" CommandName="CustomSort" CommandArgument="OrderWithinSecton|DESC" CssClass="arrow-icon" ToolTip="Sort Descending" CausesValidation="False">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownOrder" runat="server" CommandName="CustomSort" CommandArgument="OrderWithinSecton|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending" CausesValidation="False">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortOrder" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate><%# Eval("OrderWithinSecton") %></ItemTemplate>
</asp:TemplateField>
        <asp:TemplateField HeaderText="Section" SortExpression="KPI_Section">
    <HeaderTemplate>
        <div class="sortable-header">
            Section
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpSection" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="KPI_Section|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownSection" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="KPI_Section|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortSection" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate><%# Eval("KPI_Section") %></ItemTemplate>
</asp:TemplateField>
        <asp:TemplateField HeaderText="Constraints" SortExpression="Constraints">
    <HeaderTemplate>
        <div class="sortable-header">
            Constraints
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpConstraints" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Constraints|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownConstraints" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Constraints|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortConstraints" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate>
        <%# Eval("Constraints") %>
    </ItemTemplate>
</asp:TemplateField>
    <asp:TemplateField HeaderText="Subject_ME_Email" SortExpression="Subject_ME_Email">
    <HeaderTemplate>
        <div class="sortable-header">
            Subject_ME_Email
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpSubject_ME_Email" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Subject_ME_Email|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownSubject_ME_Email" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Subject_ME_Email|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortSubject_ME_Email" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate>add
        <%# Eval("Subject_ME_Email") %>
    </ItemTemplate>
</asp:TemplateField>
             <asp:TemplateField HeaderText="Objective/Subjective" SortExpression="Objective/Subjective">
    <HeaderTemplate>
        <div class="sortable-header">
            Objective/Subjective
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpObjective_Subjective" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Objective/Subjective|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownObjective_Subjective" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Objective/Subjective|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortObjective_Subjective" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate>
        <%# Eval("Objective/Subjective") %>
    </ItemTemplate>
</asp:TemplateField>
             <asp:TemplateField HeaderText="Comments" SortExpression="Comments">
    <HeaderTemplate>
        <div class="sortable-header">
            Comments
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpComments" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Comments|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownComments" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Comments|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortComments" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate>
        <%# Eval("Comments") %>
    </ItemTemplate>
</asp:TemplateField>
                     <asp:TemplateField HeaderText="Frequency" SortExpression="Frequency">
    <HeaderTemplate>
        <div class="sortable-header">
            Frequency
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpFrequency" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Frequency|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownFrequency" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Frequency|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortFrequency" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate>
        <%# Eval("Frequency") %>
    </ItemTemplate>
</asp:TemplateField>
    <asp:TemplateField HeaderText="Data delay in Reporting Period" SortExpression="Data_delay_in_Reporting_Period">
    <HeaderTemplate>
        <div class="sortable-header">
            Data delay in Reporting Period
            <span class="sort-arrows">
                <asp:LinkButton ID="btnSortUpData_delay_in_Reporting_Period" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Data_delay_in_Reporting_Period|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                <asp:LinkButton ID="btnSortDownData_delay_in_Reporting_Period" runat="server" CommandName="CustomSort" CausesValidation="False"
                    CommandArgument="Data_delay_in_Reporting_Period|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
            </span>
            <asp:Label ID="lblCurrentSortData_delay_in_Reporting_Period" runat="server" CssClass="sort-indicator"></asp:Label>
        </div>
    </HeaderTemplate>
    <ItemTemplate>
        <%# Eval("Data_delay_in_Reporting_Period") %>
    </ItemTemplate>
</asp:TemplateField>
    <asp:TemplateField HeaderText="Active" SortExpression="Active">
        <HeaderTemplate>
            <div class="sortable-header">
                Active
                <span class="sort-arrows"> 
                    <asp:LinkButton ID="btnSortUpActive" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Active|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownActive" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="Active|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortActive" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("Active").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG DIVISINAL" SortExpression="FLAG_DIVISINAL">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG DIVISINAL
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpDiv" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_DIVISINAL|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownDiv" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_DIVISINAL|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortDiv" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_DIVISINAL").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG VENDOR" SortExpression="FLAG_VENDOR">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG VENDOR
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpVendor" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_VENDOR|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownVendor" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_VENDOR|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortVendor" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_VENDOR").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG ENGAGEMENTID" SortExpression="FLAG_ENGAGEMENTID">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG ENGAGEMENTID
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpEng" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_ENGAGEMENTID|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownEng" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_ENGAGEMENTID|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortEng" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_ENGAGEMENTID").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG CONTRACTID" SortExpression="FLAG_CONTRACTID">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG CONTRACTID
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpContract" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_CONTRACTID|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownContract" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_CONTRACTID|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortContract" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_CONTRACTID").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG COSTCENTRE" SortExpression="FLAG_COSTCENTRE">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG COSTCENTRE
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpCC" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_COSTCENTRE|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownCC" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_COSTCENTRE|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortCC" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_COSTCENTRE").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG DEUBALvl4" SortExpression="FLAG_DEUBALvl4">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG DEUBALvl4
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpLvl4" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_DEUBALvl4|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownLvl4" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_DEUBALvl4|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortLvl4" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_DEUBALvl4").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG HRID" SortExpression="FLAG_HRID">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG HRID
                <span class="sort-arrows">
                    <asp:LinkButton ID="btnSortUpHRID" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_HRID|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownHRID" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_HRID|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortHRID" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_HRID").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
    <asp:TemplateField HeaderText="FLAG REQUESTID" SortExpression="FLAG_REQUESTID">
        <HeaderTemplate>
            <div class="sortable-header">
                FLAG REQUESTID
                <span class="sort-arrows"> 
                    <asp:LinkButton ID="btnSortUpReq" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_REQUESTID|DESC" CssClass="arrow-icon" ToolTip="Sort Descending">&#9650;</asp:LinkButton>
                    <asp:LinkButton ID="btnSortDownReq" runat="server" CommandName="CustomSort" CausesValidation="False"
                        CommandArgument="FLAG_REQUESTID|ASC" CssClass="arrow-icon" ToolTip="Sort Ascending">&#9660;</asp:LinkButton>
                </span>
                <asp:Label ID="lblCurrentSortReq" runat="server" CssClass="sort-indicator"></asp:Label>
            </div>
        </HeaderTemplate>
        <ItemTemplate><%# If(Eval("FLAG_REQUESTID").ToString() = "Y", "YES", "NO") %></ItemTemplate>
    </asp:TemplateField>
</Columns>
</asp:GridView>
        </div>
        </div>

</asp:Content>
