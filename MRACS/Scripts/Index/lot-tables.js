    function get_all() {
        load_spinner();

        if ($.fn.DataTable.isDataTable('#mytbl')) {
            $('#mytbl').DataTable().destroy();
        }
        // adjust1 table (ok)
        const table = $('#mytbl').DataTable({
            serverSide: true,
            processing: true,
            pagingType: 'simple_numbers',
            deferRender: true,
            pageLength: 10,
            lengthMenu: [[10, 50, 100], [10, 50, 100]],
            order: [[5, 'desc']],
            ajax: {
                url: '../Loads/loadalldata.aspx/GetData',
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    return JSON.stringify({
                        start: d.start,
                        length: d.length,
                        search: d.search.value,
                        pkgFilter: $('#package-filter1').val(),
                        deviceFilter: $('#device-filter1').val(),
                        locationFilter: $('#location-filter1').val()
                    });
                },
                dataSrc: function (json) {
                    console.log("Full response from server:", json);

                    if (json?.d) {
                        json.recordsTotal = json.d.recordsTotal;
                        json.recordsFiltered = json.d.recordsFiltered;

                        const data = json.d.data;

                        if (Array.isArray(data)) {
                            return data;
                        } else {
                            console.warn("Data array not found in server response.");
                            return [];
                        }
                    } else {
                        console.warn("Invalid response format.");
                        return [];
                    }
                },
                error: function (xhr, status, error) {
                    console.error('Error fetching data:', error);
                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: xhr.responseText || error,
                    });
                    unload_spinner();
                }
            },

            columns: [
                //{ title: "QAT Status", data: "status" },
                { title: "Keep Sample", data: "keepsample" },
                { title: "Lot Number", data: "lotnumber" },
                { title: "Lot Type", data: "lot_type" },
                { title: "Package", data: "pkg" },
                { title: "Device", data: "device" },
                { title: "Location", data: "deki_location" },
                { title: "Created By", data: "proceedby" },
                { title: "Date Added", data: "dateadded" },
                { title: "Date Updated", data: "dateupdated" },
                {
                    title: "QAT",
                    data: function (row) {
                        return row.lotnumber + " " + row.keepsample;
                    },
                    render: function (data, type, row) {
                        return `
        <div class="dropdown">
            <button class="btn dropdown-toggle" style="color:white;background-color:#26648E"
                onclick="load_lot_status('${row.lotnumber}', '${row.keepsample}')"
                type="button" data-bs-toggle="dropdown" aria-expanded="false">
                <i class="fa fa-pen-to-square"></i>
            </button>
            <ul class="dropdown-menu">
                <li><button class="dropdown-item my-btn-1" onclick="get_pnashi_data('${row.lotnumber}', 'PNASHI NG')">Edit Pnashi NG</button></li>
                <li><button class="dropdown-item my-btn-2" onclick="get_ong_data('${row.lotnumber}', 'OS NG')">Edit OS NG</button></li>
                <li><button class="dropdown-item my-btn-3" onclick="get_ft_a1_data('${row.lotnumber}', 'FT A1')">Edit FT A1 NG</button></li>
                <li><button class="dropdown-item my-btn-4" onclick="get_ft_a2_data('${row.lotnumber}', 'FT A2')">Edit FT A2 NG</button></li>
                <li><button class="dropdown-item my-btn-5" onclick="get_ft_a3_data('${row.lotnumber}', 'FT A3')">Edit FT A3 NG</button></li>
                <li><button class="dropdown-item my-btn-6" onclick="get_ft_a4_data('${row.lotnumber}', 'FT A4')">Edit FT A4 NG</button></li>
                <li><button class="dropdown-item my-btn-7" onclick="get_ft_a5_data('${row.lotnumber}', 'FT A5')">Edit FT A5 NG</button></li>
                <li><button class="dropdown-item my-btn-8" onclick="get_tp1_data('${row.lotnumber}', 'TP NG')">Edit TP NG DEKI</button></li>
                <li><button class="dropdown-item my-btn-9" onclick="get_tp_data('${row.lotnumber}', 'TP NG')">Edit TP NG with QAT</button></li>
                <li><button class="dropdown-item my-btn-10" onclick="get_tpm_data('${row.lotnumber}', 'MECHA TP')">Edit TP MECHA</button></li>
            </ul>
        </div>`;
                    }
                },
                {
                    title: "PREVIEW",
                    data: function (row) {
                        return row.lotnumber + " " + row.keepsample;
                    },
                    render: function (data, type, row) {
                        return `
        <div class="dropdown">
            <button class="btn dropdown-toggle" style="color:white;background-color:#26648E"
                onclick="load_lot_status('${row.lotnumber}', '${row.keepsample}')"
                type="button" data-bs-toggle="dropdown" aria-expanded="false">
                <i class="fa fa-file-pdf"></i>
            </button>
            <ul class="dropdown-menu">
                <li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data('${row.lotnumber}', 'PNASHI NG', 'pnashi')">View Pnashi NG</a></li>
                <li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data('${row.lotnumber}', 'OS NG', 'osng')">View OS NG</a></li>
                <li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data('${row.lotnumber}', 'FT A1', 'fta1')">View FT A1 NG</a></li>
                <li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data('${row.lotnumber}', 'FT A2', 'fta2')">View FT A2 NG</a></li>
                <li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data('${row.lotnumber}', 'FT A3', 'fta3')">View FT A3 NG</a></li>
                <li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data('${row.lotnumber}', 'FT A4', 'fta4')">View FT A4 NG</a></li>
                <li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data('${row.lotnumber}', 'FT A5', 'fta5')">View FT A5 NG</a></li>
                <li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>
                <li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>
                <li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>
            </ul>
        </div>`;
                    }
                }
            ],
            createdRow: function (row, data) {
                const statusText = data.status;
                if (colorMapping.hasOwnProperty(statusText)) {
                    const cell = $('td', row).eq(0);
                    const color = colorMapping[statusText];
                    const span = $('<span>').text(statusText).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: color,
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center',
                    });
                    cell.empty().append(span);
                }
            }
        });
        unload_spinner();
        $('#package-filter1, #device-filter1, #location-filter1').on('change keyup', function () {
            table.ajax.reload();
        });
    }

    var table;
    function loadDevicesDropdown() {
        $.ajax({
            url: '../Loads/loadalldata_normal.aspx/GetDevices',
            type: 'POST',
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            success: function (response) {
                const devices = JSON.parse(response.d);
                const $dropdown = $('#device-filter');
                $dropdown.empty().append('<option value="">All Devices</option>');

                devices.forEach(device => {
                    if (device) {
                        $dropdown.append(`<option value="${device}">${device}</option>`);
                    }
                });
            },
            error: function (xhr, status, error) {
                console.error("Failed to load packages:", error);
            }
        });
        $.ajax({
            url: '../Loads/loadalldata_normal.aspx/GetPackages',
            type: 'POST',
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            success: function (response) {
                const packages = JSON.parse(response.d);
                const $dropdown = $('#package-filter');
                $dropdown.empty().append('<option value="">All Packages</option>');

                packages.forEach(pkg => {
                    if (pkg) {
                        $dropdown.append(`<option value="${pkg}">${pkg}</option>`);
                    }
                });
            },
            error: function (xhr, status, error) {
                console.error("Failed to load packages:", error);
            }
        });
    }

    function get_all_normal() {
        load_spinner();



        if ($.fn.DataTable.isDataTable('#mytbl4')) {
            const existing = $('#mytbl4').DataTable();
            existing.clear();
            existing.destroy();
            $('#mytbl4').empty();
        }


        const table = $('#mytbl4').DataTable({
            serverSide: true,
            processing: true,
            scrollX: true,
            scrollCollapse: true,
            autoWidth: false,
            pagingType: 'simple_numbers',
            ajax: {
                url: '../Loads/loadalldata_normal.aspx/GetData',
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    const payload = {
                        start: d.start,
                        length: d.length,
                        search: d.search.value,
                        lotType: $('#lottype-filter').val(),
                        package: $('#package-filter').val(),
                        device: $('#device-filter').val(),
                        qrSearch: $('#txt_lotslipqr_search1').val(),
                        startDate: $('#start-date').val(),
                        endDate: $('#end-date').val()
                    };
                    console.log("Sending filters:", payload);
                    return JSON.stringify(payload);
                },
                dataSrc: function (json) {

                    console.log("Raw response from server:", json);

                    if (json?.d) {
                        let parsed;
                        try {
                            parsed = JSON.parse(json.d);
                        } catch (e) {
                            console.error("Failed to parse json.d:", e);
                            return [];
                        }

                        // Log parsed data for debugging
                        console.log("Parsed data:", parsed);

                        // Set total records for DataTables
                        json.recordsTotal = parsed.recordsTotal;
                        json.recordsFiltered = parsed.recordsFiltered;

                        return parsed.data || [];
                    } else {
                        console.warn("Invalid response format.");
                        return [];
                    }

                },
                error: function (xhr, status, error) {
                    console.error('Error fetching data:', error);
                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: xhr.responseText || error,
                    });
                    unload_spinner();
                }
            },
            columns: [
                { title: "Keep Sampling", data: "deki_keepsampling", render: data => data?.toUpperCase() || '' },
                { title: "Lot Number", data: "lotnumber", render: data => data?.toUpperCase() || '' },
                { title: "Lot Type", data: "lot_type", render: data => data?.toUpperCase() || '' },
                { title: "Package", data: "pkg", render: data => data?.toUpperCase() || '' },
                { title: "Device", data: "device", render: data => data?.toUpperCase() || '' },
                { title: "Created By", data: "proceedby", render: data => data?.toUpperCase() || '' },
                { title: "With Feedback?", data: "withfeedback", render: data => data?.toUpperCase() || '' },
                { title: "Ks Qty", data: "qty" },
                { title: "Pn/N", data: null, render: (data, type, row) => `${row.pn || ''}/${row.n || ''}` },
                { title: "Remarks", data: "remarks", render: data => data?.toUpperCase() || '' },
                { title: "Date Added", data: "dateadded" },
                { title: "Location", data: "dateupdated", render: data => data?.toUpperCase() || '' },
                {
                    title: "DEKI",
                    data: null,
                    render: (data, type, row) => {
                        return `<button class="btn edit-btn-deki" style="color:white;background-color:#26648E"
                    onclick="get_deki_data('${row.lotnumber}', '${row.deki_keepsampling}')" type="button">
                    <i class="fa fa-pen-to-square"></i></button>`;
                    }
                }
            ],
            createdRow: function (row, data, dataIndex) {
                const statusText = data.deki_keepsampling;
                if (colorMapping.hasOwnProperty(statusText)) {
                    const cell = $('td', row).eq(0);
                    const color = colorMapping[statusText];
                    const span = $('<span>').text(statusText).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: color,
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    });
                    cell.empty().append(span);
                }

                const cleaned_devices = special_devices.map(item => item.device.replace(/\s+/g, ''));
                const devicetext = data.device.replace(/\s+/g, '');
                if (cleaned_devices.includes(devicetext)) {
                    const cell = $('td', row).eq(4);
                    const span = $('<span>').text(devicetext).css({
                        display: 'inline-block',
                        padding: '5px 10px',
                        borderRadius: '20px',
                        backgroundColor: 'blue',
                        color: 'white',
                        fontWeight: 'bold',
                        whiteSpace: 'nowrap',
                        width: '100%',
                        textAlign: 'center'
                    }).addClass('blinking');
                    cell.empty().append(span);
                }

                if (isdisabled === "yes") {
                    const cell = $('td', row).eq(12);
                    const button = cell.find('.edit-btn-deki');
                    button.addClass('disabled').prop('disabled', true);
                }
            },
            drawCallback: function () {
                table.columns.adjust();
                resizeChart('main1');
                unload_spinner();
            }
        });

        $('#lottype-filter, #package-filter, #device-filter, #txt_lotslipqr_search1, #start-date, #end-date')
            .on('change keyup', function () {
                table.page(0).draw('page');
            })
            .on('keypress', function (e) {
                if (e.which === 13) {
                    e.preventDefault();
                }
            });
    }

    function edit_flow_form(param_lotno) {

        var url;
        var data;
        var method;

        url = 'index.aspx/get_flow_func';
        data = JSON.stringify({ lotnumber: param_lotno });
        method = 'POST';

        $.ajax({
            type: method,
            url: url,
            dataType: 'JSON',
            contentType: "application/json; charset=utf-8",
            data: data,
            success: function (response) {
                if (response.d === null) {
                    $('#txt_lotno_edit').val('');
                    Swal.fire({
                        icon: "info",
                        title: "Uh-oh..",
                        text: "No lot found!",

                    });
                } else {
                    $('#txt_lotno_edit').val(param_lotno);




                    if (response.d[0].pnashing === 'true') {
                        $('#p_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#p_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].osng === 'true') {
                        $('#os_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#os_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta1ng === 'true') {
                        $('#fta1_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta1_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta2ng === 'true') {
                        $('#fta2_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta2_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta3ng === 'true') {
                        $('#fta3_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta3_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta4ng === 'true') {
                        $('#fta4_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta4_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    if (response.d[0].fta5ng === 'true') {
                        $('#fta5_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#fta5_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }




                    if (response.d[0].tpng === 'false' && response.d[0].tpng1 === 'true') {
                        $('#tp_checkbox_edit').prop("checked", true).prop("disabled", true);
                        $('#tp_checkbox_t11_edit').prop("checked", false).prop("disabled", true);

                    } else if (response.d[0].tpng === 'true' && response.d[0].tpng1 === 'false') {
                        $('#tp_checkbox_t11_edit').prop("checked", true).prop("disabled", true);
                        $('#tp_checkbox_edit').prop("checked", false).prop("disabled", true);
                    } else {
                        $('#tp_checkbox_edit').prop("disabled", false).prop("checked", false);
                        $('#tp_checkbox_t11_edit').prop("disabled", false).prop("checked", false);
                    }



                    if (response.d[0].tpmng === 'true') {
                        $('#tp_m_checkbox_edit').prop("checked", true).prop("disabled", true);
                    } else {
                        $('#tp_m_checkbox_edit').prop("checked", false).prop("disabled", false);
                    }

                    Swal.fire({
                        icon: "success",
                        title: "Lot Found :)",
                        text: "Please select forms that needs to be filled. you can select multiple checkbox, click 'Add' if you're done.",

                    });

                }

            }
        });


        if (!fname && !lname) {
            Swal.fire({
                icon: "info",
                title: "Uh-oh..",
                text: "You need to login first to access this!",

            });
        }
        else {
            $('#mdl_editlotlbl').modal('show');
        }
    }

