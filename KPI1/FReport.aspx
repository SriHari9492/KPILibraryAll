<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="FReport.aspx.vb" Inherits="KPI1.FReport" %>

<%@ Register Src="~/Controls/FilterBoxControl.ascx" TagPrefix="uc" TagName="FilterBox" %>

<%@ Register Src="~/Controls/MultiSelectFilter.ascx" TagPrefix="uc" TagName="MultiSelectFilter" %>


<!DOCTYPE html>

<html>
<head runat="server">
    <title>Stakeholder Report</title>

  <script>

        //document.addEventListener("DOMContentLoaded", function () {

        //    console.log("StakeholderReport.js Loaded");

        //    // SINGLE SELECT HANDLER
        //    window.handleSingleSelect = function (cbListClientId, index) {

        //        let cbList = document.getElementById(cbListClientId);
        //        if (!cbList) return;

        //        let items = cbList.querySelectorAll("input[type='checkbox']");
        //        items.forEach((box, i) => {
        //            if (i !== index) box.checked = false;
        //        });

        //        updateText(cbList);
        //        updateReportDates(cbList);
        //    };


            // UPDATE TEXTBOX
            //function updateText(cbList) {
            //    let wrapper = cbList.closest(".listViewBox");
            //    let txt = wrapper.previousElementSibling.querySelector("input[type='text']");
            //    let labels = cbList.querySelectorAll("label");
            //    let boxes = cbList.querySelectorAll("input[type='checkbox']");

            //    let selected = [];

            //    boxes.forEach((b, i) => {
            //        if (b.checked)
            //            selected.push(labels[i].innerText.trim());
            //    });)

            //    txt.value = selected.join(",");
            //}

            //// AUTO UPDATE REPORTFROM / REPORTTO
            //function updateReportDates(cbList) {38

            //    let wrapper = cbList.closest(".listViewBox");
            //    let period = wrapper.previousElementSibling.querySelector("input[type='text']").value;

            //    if (!period) return;

            //    fetch("GetQuarterDates.aspx?period=" + period)
            //        .then(r => r.json())
            //        .then(d => {

            //            //document.getElementById("ctl00_MainContent_FilterBoxControl_fltReportFrom_ListView_TextBox").value = d.from;
            //            //document.getElementById("ctl00_MainContent_FilterBoxControl_fltReportTo_ListView_TextBox").value = d.to;

            //            const fromBox = document.getElementById("ctl00_MainContent_FilterBoxControl_fltReportFrom_ListView_TextBox");
            //            const toBox = document.getElementById("ctl00_MainContent_FilterBoxControl_fltReportTo_ListView_TextBox");
            //            if (fromBox) fromBox.value = d.from;
            //            if (toBox) toBox.value = d.to;


            //        });
            //}







                const fromBox = document.getElementById("ctl00_MainContent_FilterBoxControl_fltReportFrom_ListView_TextBox");
                const toBox = document.getElementById("ctl00_MainContent_FilterBoxControl_fltReportTo_ListView_TextBox")
                document.addEventListener("DOMContentLoaded", function () {
                    // ... rest of your code ...

                    function updateReportDates(cbList) {
                        let wrapper = cbList.closest(".ms-wrapper");
                        let period = wrapper.querySelector("input.ms-text").value;

                        if (!period) return;

                        fetch("GetQuarterDates.aspx?period=" + encodeURIComponent(period))
                            .then(r => r.json())
                            .then(d => {
                                document.getElementById(reportFromBoxId).value = d.from;
                                document.getElementById(reportToBoxId).value = d.to;
                            });
                    }
                });
  
      

  </script>


<%--    <script>
        document.addEventListener("DOMContentLoaded", function () {

            // Find all MultiSelectFilter containers marked as single-select
            const wrappers = document.querySelectorAll('.ms-wrapper[data-single-select="true"]');

            wrappers.forEach(wrapper => {
                const filterId = wrapper.getAttribute('data-filter-id');
                if (!filterId) return;

                // Find the CheckBoxList's generated <table> by its ID pattern
                const checkBoxTable = document.getElementById(filterId + '_CheckBoxList');
                if (!checkBoxTable) return;

                const textBox = wrapper.querySelector('.ms-text');
                if (!textBox) return;

                // Get all checkboxes inside this table
                const checkboxes = checkBoxTable.querySelectorAll('input[type="checkbox"]');

                checkboxes.forEach(cb => {
                    cb.addEventListener('change', function () {
                        if (this.checked) {
                            // Uncheck all other checkboxes in this group
                            checkboxes.forEach(otherCb => {
                                if (otherCb !== this) {
                                    otherCb.checked = false;
                                }
                            });

                            // Update text box with ONLY the selected item's label text
                            let selectedLabel = '';
                            const label = this.closest('label') ||
                                document.querySelector(`label[for="${this.id}"]`);
                            if (label) {
                                selectedLabel = label.textContent.trim() || label.innerText.trim();
                            }
                            textBox.value = selectedLabel;

                            // Optional: Close dropdown after selection
                            const panel = wrapper.querySelector('.ms-panel');
                            if (panel) {
                                panel.style.display = 'none';
                            }

                        } else {
                            // If user unchecks the last one, clear text
                            textBox.value = '';
                        }
                    });
                });
            });

        });
    </script>--%>


<%--   <script>
        document.addEventListener("DOMContentLoaded", function () {

            // Find all MultiSelectFilter containers marked as single-select
            const wrappers = document.querySelectorAll('.ms-wrapper[data-single-select="true"]');

            wrappers.forEach(wrapper => {
                const filterId = wrapper.getAttribute('data-filter-id');
                if (!filterId) return;

                // Find the CheckBoxList's generated <table> by its ID pattern
                const checkBoxTable = document.getElementById(filterId + '_CheckBoxList');
                if (!checkBoxTable) return;

                const textBox = wrapper.querySelector('.ms-text');
                if (!textBox) return;

                const panel = wrapper.querySelector('.ms-panel');
                const toggleBtn = wrapper.querySelector('.ms-btn');

                // Get all checkboxes inside this table
                const checkboxes = checkBoxTable.querySelectorAll('input[type="checkbox"]');

                // Function to sync checkboxes with text box value
                function syncCheckboxes() {
                    const currentText = textBox.value.trim();
                    checkboxes.forEach(cb => {
                        const label = cb.closest('label') ||
                            document.querySelector(`label[for="${cb.id}"]`);
                        if (label) {
                            const labelText = label.textContent.trim() || label.innerText.trim();
                            cb.checked = (labelText === currentText);
                        }
                    });
                }

                // Attach change listener to each checkbox
                checkboxes.forEach(cb => {
                    cb.addEventListener('change', function () {
                        if (this.checked) {
                            // Uncheck all other checkboxes in this group
                            checkboxes.forEach(otherCb => {
                                if (otherCb !== this) {
                                    otherCb.checked = false;
                                }
                            });

                            // Update text box with ONLY the selected item's label text
                            let selectedLabel = '';
                            const label = this.closest('label') ||
                                document.querySelector(`label[for="${this.id}"]`);
                            if (label) {
                                selectedLabel = label.textContent.trim() || label.innerText.trim();
                            }
                            textBox.value = selectedLabel;

                            // Optional: Close dropdown after selection
                            panel.style.display = 'none';

                        } else {
                            // If user unchecks the last one, clear text
                            textBox.value = '';
                        }
                    });
                });

                // Attach click listener to toggle button to sync checkboxes on open
                toggleBtn.addEventListener('click', function (e) {
                    e.preventDefault();
                    if (panel.style.display === 'none' || !panel.style.display) {
                        // Opening dropdown → sync checkboxes with current text box value
                        syncCheckboxes();
                        panel.style.display = 'block';
                    } else {
                        panel.style.display = 'none';
                    }
                });

            });

        });
  
       
    </script>--%>




    <script>
        document.addEventListener("DOMContentLoaded", function () {

            // Find all MultiSelectFilter containers marked as single-select
            const wrappers = document.querySelectorAll('.ms-wrapper[data-single-select="true"]');

            wrappers.forEach(wrapper => {
                const filterId = wrapper.getAttribute('data-filter-id');
                if (!filterId) return;

                // Find the CheckBoxList's generated <table> by its ID pattern
                const checkBoxTable = document.getElementById(filterId + '_CheckBoxList');
                if (!checkBoxTable) return;

                const textBox = wrapper.querySelector('.ms-text');
                if (!textBox) return;

                const panel = wrapper.querySelector('.ms-panel');
                const toggleBtn = wrapper.querySelector('.ms-btn');

                // Get all checkboxes inside this table
                const checkboxes = checkBoxTable.querySelectorAll('input[type="checkbox"]');

                // Function to sync checkboxes with text box value
                function syncCheckboxes() {
                    const currentText = textBox.value.trim();
                    checkboxes.forEach(cb => {
                        const label = cb.closest('label') ||
                            document.querySelector(`label[for="${cb.id}"]`);
                        if (label) {
                            const labelText = label.textContent.trim() || label.innerText.trim();
                            cb.checked = (labelText === currentText);
                        }
                    });
                }

                // Attach change listener to each checkbox
                checkboxes.forEach(cb => {
                    cb.addEventListener('change', function () {
                        if (this.checked) {
                            // Uncheck all other checkboxes in this group
                            checkboxes.forEach(otherCb => {
                                if (otherCb !== this) {
                                    otherCb.checked = false;
                                }
                            });

                            // Update text box with ONLY the selected item's label text
                            let selectedLabel = '';
                            const label = this.closest('label') ||
                                document.querySelector(`label[for="${this.id}"]`);
                            if (label) {
                                selectedLabel = label.textContent.trim() || label.innerText.trim();
                            }
                            textBox.value = selectedLabel;

                            // Optional: Close dropdown after selection
                            panel.style.display = 'none';

                        } else {
                            // If user unchecks the last one, clear text
                            textBox.value = '';
                        }
                    });
                });

                // Attach click listener to toggle button to sync checkboxes on open
                toggleBtn.addEventListener('click', function (e) {
                    e.preventDefault();
                    if (panel.style.display === 'none' || !panel.style.display) {
                        // Opening dropdown → sync checkboxes with current text box value
                        syncCheckboxes();
                        panel.style.display = 'block';
                    } else {
                        panel.style.display = 'none';
                    }
                });

            });

        });
    </script>


    <style>
      .filter-panel {
            padding: 12px;
              background: #f0f0f0;
            border: 1px solid #ccc;
            margin-bottom: 20px;
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true" />

        <div class="filter-panel">
            <uc:FilterBox ID="FilterBoxControl" runat="server" />
        </div>

        <asp:Panel ID="pnlReport" runat="server">
            <asp:Literal ID="litMessage" runat="server"></asp:Literal>
        </asp:Panel>





    </form>
</body>  
</html>