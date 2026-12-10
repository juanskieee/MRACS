    async function downloadNormalFilteredExcel() {
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
            return;
        }

        const lotType = $('#lottype-filter').val() || '';
        const pkg = $('#package-filter').val() || '';
        const device = $('#device-filter').val() || '';
        const qrSearch = $('#txt_lotslipqr_search1').val() || '';
        const { value: dates } = await Swal.fire({
            title: 'Select Export Date Range',
            html: `
                <div style="display:flex;flex-direction:column;align-items:flex-start;gap:8px;width:100%;">
                    <div class="small text-body-secondary text-start">Includes matching lots by Date Added.</div>
                    <label for="deki-export-start-date">Start Date</label>
                    <input id="deki-export-start-date" type="date" class="swal2-input" style="margin:0;width:100%;" />
                    <label for="deki-export-end-date">End Date</label>
                    <input id="deki-export-end-date" type="date" class="swal2-input" style="margin:0;width:100%;" />
                </div>`,
            focusConfirm: false,
            showCancelButton: true,
            confirmButtonText: 'Export',
            preConfirm: () => {
                const startDate = document.getElementById('deki-export-start-date').value;
                const endDate = document.getElementById('deki-export-end-date').value;
                if (!startDate || !endDate || startDate > endDate) {
                    Swal.showValidationMessage('Please select a valid Start Date and End Date.');
                    return false;
                }
                return { startDate, endDate };
            }
        });

        if (!dates) return;

        Swal.fire({
            title: 'Generating',
            allowOutsideClick: false,
            allowEscapeKey: false,
            showConfirmButton: false,
            didOpen: () => Swal.showLoading()
        });

        $.ajax({
            type: "POST",
            url: "../Loads/loadalldata_normal.aspx/ExportToExcel",
            data: JSON.stringify({
                lotType: lotType,
                package: pkg,
                device: device,
                qrSearch: qrSearch,
                startDate: dates.startDate,
                endDate: dates.endDate
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                Swal.close();
                if (!response.d) {
                    Swal.fire({ icon: "info", title: "No Matching Records", text: "No records match the selected filters and date range." });
                    return;
                }

                Swal.fire({ icon: "success", title: "Export Complete", text: "Your file is ready." });
                window.location.href = new URL(response.d, baseurl).href;
            },
            error: function (xhr, status, error) {
                Swal.close();
                Swal.fire({
                    icon: "error",
                    title: "Download Failed",
                    text: xhr.responseJSON?.Message || error || "Unable to generate the report."
                });
            }
        });
    }


    // Updated By 13999
    // Added SweetAlert Date Range Selection For Excel Export
    async function downloadFilteredExcel() {

        // Added By 13999
        // Verify user is logged in before allowing export
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
            return;
        }

        // Existing filter values from QAT page
        // Updated By 13999: Included in export filtering
        const pkg = $('#package-filter1').val() || '';
        const device = $('#device-filter1').val() || '';
        const location = $('#location-filter1').val() || '';

        // Updated By 13999
        // Prompt user to select a date range before exporting
        // This prevents exporting the entire MRACS_Data table,
        // which may cause SQL timeout due to excessive records
        const { value: dates } = await Swal.fire({
            title: 'Select Export Date Range',
            html: `
                <div style="
                    display:flex;
                    flex-direction:column;
                    align-items:flex-start;
                    gap:8px;
                    width:100%;
                ">
                    <div class="small text-body-secondary text-start">Includes matching MRANK records by Date Added.</div>
                    <label for="swal-start-date">
                        Start Date
                    </label>

                    <input
                        id="swal-start-date"
                        type="date"
                        class="swal2-input"
                        style="margin:0;width:100%;"
                    />

                    <label for="swal-end-date">
                        End Date
                    </label>

                    <input
                        id="swal-end-date"
                        type="date"
                        class="swal2-input"
                        style="margin:0;width:100%;"
                    />
                </div>
            `,
            focusConfirm: false,
            showCancelButton: true,
            confirmButtonText: 'Export',
            preConfirm: () => {
                const startDate = document.getElementById('swal-start-date').value;
                const endDate = document.getElementById('swal-end-date').value;

                if (!startDate || !endDate || startDate > endDate) {
                    Swal.showValidationMessage(
                        'Please select a valid Start Date and End Date.'
                    );
                    return false;
                }

                return { startDate, endDate };
            }
        });

        // Updated By 13999
        // User clicked Cancel
        if (!dates)
            return;

        // Updated By 13999
        // Display loading indicator while generating export file
        Swal.fire({
            title: 'Generating',
            allowOutsideClick: false,
            allowEscapeKey: false,
            showConfirmButton: false,
            didOpen: () => {
                Swal.showLoading();
            }
        });

        $.ajax({

            type: "POST",

            // Updated By 13999
            // Call server-side export method
            url: "../Loads/loadalldata.aspx/ExportFilteredToExcel",

            // Updated By 13999
            // Send page filters and user-selected date range
            data: JSON.stringify({
                pkgFilter: pkg,
                deviceFilter: device,
                locationFilter: location,
                startDate: dates.startDate,
                endDate: dates.endDate
            }),

            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                // Updated By 13999
                // Close loading dialog
                Swal.close();

                // Updated By 13999
                // Export successfully generated
                const fileUrl = response.d;
                if (!response.d) {
                    Swal.fire({ icon: "info", title: "No Matching Records", text: "No records match the selected filters and date range." });
                    return;
                }

                Swal.fire({
                    icon: "success",
                    title: "Export Complete",
                    text: "Your file is ready."
                });

                // Updated By 13999
                // Download file without opening a new browser tab
                window.location.href = new URL(fileUrl, baseurl).href;
            },

            error: function (xhr, status, error) {

                // Updated By 13999
                // Close loading dialog before displaying error
                Swal.close();

                // Updated By 13999
                // Display server-side export errors
                Swal.fire({
                    icon: "error",
                    title: "Download Failed",
                    text: xhr.responseText || error
                });
            }
        });
    }

    // Export all matching QAT WIP and Done Lots, not just the current table page.
    async function downloadQatFilteredExcel() {
        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!"
            });
            return;
        }

        const location = getFloorFilter('#qat-floor-filter');
        const { value: dates } = await Swal.fire({
            title: 'Select Export Date Range',
            html: `
                <div style="display:flex;flex-direction:column;align-items:flex-start;gap:8px;width:100%;">
                    <div class="small text-body-secondary text-start">Includes XSD-encoded lots by their latest update date.</div>
                    <label for="qat-export-start-date">Start Date</label>
                    <input id="qat-export-start-date" type="date" class="swal2-input" style="margin:0;width:100%;" />
                    <label for="qat-export-end-date">End Date</label>
                    <input id="qat-export-end-date" type="date" class="swal2-input" style="margin:0;width:100%;" />
                </div>`,
            focusConfirm: false,
            showCancelButton: true,
            confirmButtonText: 'Export',
            preConfirm: () => {
                const startDate = document.getElementById('qat-export-start-date').value;
                const endDate = document.getElementById('qat-export-end-date').value;
                if (!startDate || !endDate || startDate > endDate) {
                    Swal.showValidationMessage('Please select a valid Start Date and End Date.');
                    return false;
                }
                return { startDate, endDate };
            }
        });

        if (!dates)
            return;

        Swal.fire({
            title: 'Generating',
            allowOutsideClick: false,
            allowEscapeKey: false,
            showConfirmButton: false,
            didOpen: () => Swal.showLoading()
        });

        $.ajax({
            type: "POST",
            url: "../Loads/load_lotstatus.aspx/ExportQatToExcel",
            data: JSON.stringify({
                locationFilter: location,
                startDate: dates.startDate,
                endDate: dates.endDate
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",
            success: function (response) {
                Swal.close();
                if (!response.d) {
                    Swal.fire({ icon: "info", title: "No Matching Records", text: "No records match the selected filters and date range." });
                    return;
                }
                Swal.fire({
                    icon: "success",
                    title: "Export Complete",
                    text: "Your file is ready."
                });
                window.location.href = new URL(response.d, baseurl).href;
            },
            error: function (xhr, status, error) {
                Swal.close();
                Swal.fire({
                    icon: "error",
                    title: "Download Failed",
                    text: xhr.responseJSON?.Message || error || "Unable to generate the report."
                });
            }
        });
    }

