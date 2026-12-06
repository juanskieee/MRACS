    function get_lot_status() {
        // reset
        if ($.fn.DataTable.isDataTable('#mytbl1')) {
            $('#mytbl1').DataTable().destroy();
            $('#mytbl1').empty();
        }

        $('#mytbl1').DataTable({
            serverSide: true,
            processing: true,
            pagingType: 'simple_numbers',
            pageLength: 10, //Revised by 13999
            lengthMenu: [[10, 50, 100], [10, 50, 100]], //Revised by 13999
            scrollX: true,
            order: [[5, 'desc']],

            ajax: {
                url: '../Loads/load_lotstatus.aspx/GetDataLazy',
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',

                // DataTables provides "d" here
                data: function (d) {
                    return JSON.stringify({
                        draw: d.draw,
                        start: d.start,
                        length: d.length,
                        search: d.search.value || '',
                        deviceFilter: $('#deviceFilter').val() || '',
                        locationFilter: getFloorFilter('#qat-floor-filter')
                    });
                },

                // unwrap ASP.NET "d"
                dataFilter: function (data) {
                    var json = JSON.parse(data);
                    return JSON.stringify(json.d); 
                },

                error: function (xhr) {
                    console.error('❌ AJAX Error:', xhr.responseText);
                }
            },

            columns: [
                {
                    title: "Status",
                    data: "status",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                {
                    title: "Lotnumber",
                    data: "lotnumber",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                {
                    title: "Device",
                    data: "device",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                {
                    title: "Location",
                    data: "deki_location",
                    render: function (data) { return (data || '').toUpperCase(); }
                },
                { title: "Lot Type", data: "lot_type" },
                {
                    title: "DateAdded",
                    data: "dateadded",
                    render: function (data) {
                        if (!data) return '';
                        try { return new Date(data).toLocaleString(); } catch { return data; }
                    }
                },
                { title: "PNASHING", data: "PNASHING" },
                { title: "OSNG", data: "OSNG" },
                { title: "FTA1 NG", data: "FT_A1_NG" },
                { title: "FTA2 NG", data: "FT_A2_NG" },
                { title: "FTA3 NG", data: "FT_A3_NG" },
                { title: "FTA4 NG", data: "FT_A4_NG" },
                { title: "FTA5 NG", data: "FT_A5_NG" },
                { title: "TPNG DEKI Only", data: "TP_NG_DEKI_ONLY" },
                { title: "TPNG With QAT", data: "TP_NG_WITH_QAT" },
                { title: "TP MECHA NG", data: "TP_M_NG" },
                {
                    title: "PREVIEW",
                    data: null,
                    render: function (data, type, row) {
                        return '<div class="dropdown">' +
                            '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" ' +
                            'onclick="load_lot_status(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\')" ' +
                            'type="button" data-bs-toggle="dropdown" aria-expanded="false"><i class="fa fa-file-pdf"></i></button>' +
                            '<ul class="dropdown-menu">' +
                            '<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'pnashi\')">View Pnashi NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'osng\')">View OS NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta1\')">View FT A1 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta2\')">View FT A2 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta3\')">View FT A3 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta4\')">View FT A4 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data(\'' + (row.lotnumber || '') + '\', \'' + (row.keepsample || '') + '\',\'fta5\')">View FT A5 NG</a></li>' +
                            '<li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>' +
                            '<li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>' +
                            '<li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>' +
                            '</ul>' +
                            '</div>';
                    }
                }
            ],

            createdRow: function (row, data) {
                // === Status styling ===
                var statusText = data.status;
                if (typeof colorMapping !== 'undefined' && colorMapping.hasOwnProperty(statusText)) {
                    var cell = $('td', row).eq(0);
                    var color = colorMapping[statusText];
                    var span = $('<span>').text(statusText).css({
                        'display': 'inline-block',
                        'padding': '5px 10px',
                        'border-radius': '20px',
                        'background-color': color,
                        'color': 'white',
                        'font-weight': 'bold',
                        'white-space': 'nowrap',
                        'width': '100%',
                        'text-align': 'center',
                    });
                    cell.empty().append(span);
                }

                // === Device styling ===
                var cleaned_devices = (window.special_devices || []).map(function (item) {
                    return (item.device || '').replace(/\s+/g, '');
                });
                var devicetext = (data.device || '').replace(/\s+/g, '');
                if (cleaned_devices.includes(devicetext)) {
                    var cell2 = $('td', row).eq(2);
                    var span2 = $('<span>').text(devicetext).css({
                        'display': 'inline-block',
                        'padding': '5px 10px',
                        'border-radius': '20px',
                        'background-color': 'blue',
                        'color': 'white',
                        'font-weight': 'bold',
                        'white-space': 'nowrap',
                        'width': '100%',
                        'text-align': 'center',
                    }).addClass('blinking');
                    cell2.empty().append(span2);
                }

                // === Icon replacements ===
                $('td', row).each(function () {
                    var cellValue = $(this).text().trim();
                    if (cellValue === 'N/A')
                        $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                    if (cellValue === 'DONE-GREEN')
                        $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                    if (cellValue === 'DONE-RED')
                        $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                    if (cellValue === 'PENDING')
                        $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                });
            }
        });

        $('#qat-floor-filter').off('change.qatFloor').on('change.qatFloor', function () {
            $('#mytbl1').DataTable().page(0).draw('page');
        });
    }

    function get_lot_status_DONE() {

        // If already initialized, just reload the current page
        if ($.fn.DataTable.isDataTable('#mytbl2')) {
            $('#mytbl2').DataTable().ajax.reload(null, false);
            return;
        }

        $('#mytbl2').DataTable({
            destroy: true,                 // safe re-init
            serverSide: true,              // true lazy load
            processing: true,              // DataTables processing indicator
            deferRender: true,             // faster DOM handling
            scrollX: true,
            pageLength: 10,
            lengthMenu: [[10, 50, 100], [10, 50, 100]], // Revised by 13999
            order: [[5, 'desc']],          // DateAdded is the 6th column (0-based index 5)
            ajax: {
                url: '../Loads/loadalldata_done.aspx/GetDone',   // ASP.NET WebMethod endpoint
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    // Map DataTables request to your WebMethod parameters
                    return JSON.stringify({
                        start: d.start,
                        length: d.length,
                        search: d.search?.value || '',
                        deviceFilter: $('#device-filter').val() || '',
                        pkgFilter: $('#package-filter').val() || '',
                        locationFilter: getFloorFilter('#done-floor-filter'),
                        startDate: $('#start-date').val() || '',
                        endDate: $('#end-date').val() || ''
                    });
                },
                dataSrc: function (json) {
                    // ASP.NET WebMethods often wrap payload in json.d (string or object)
                    const payload = json?.d
                        ? (typeof json.d === 'string' ? JSON.parse(json.d) : json.d)
                        : json;

                    if (!payload) {
                        console.warn('Unexpected server payload:', json);
                        return [];
                    }

                    // Ensure DataTables sees totals on the response (it reads them off the top-level object)
                    json.recordsTotal = payload.recordsTotal ?? 0;
                    json.recordsFiltered = payload.recordsFiltered ?? payload.recordsTotal ?? 0;

                    // Return only the array of rows
                    return payload.data || [];
                },
                error: function (xhr, status, error) {
                    console.error('DONE table load error:', error, xhr?.responseText);
                    Swal.fire({
                        icon: 'error',
                        title: 'Error Occurred!',
                        text: xhr?.responseText || error
                    });
                }
            },
            columns: [
                {
                    title: "Status",
                    data: "status",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Lotnumber",
                    data: "lotnumber",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Device",
                    data: "device",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Location",
                    data: "deki_location",
                    render: (d) => (d || '').toUpperCase()
                },
                { title: "Lot Type", data: "lot_type" },
                { title: "DateAdded", data: "dateadded" },
                { title: "PNASHING", data: "PNASHING" },
                { title: "OSNG", data: "OSNG" },
                { title: "FTA1 NG", data: "FT_A1_NG" },
                { title: "FTA2 NG", data: "FT_A2_NG" },
                { title: "FTA3 NG", data: "FT_A3_NG" },
                { title: "FTA4 NG", data: "FT_A4_NG" },
                { title: "FTA5 NG", data: "FT_A5_NG" },
                { title: "TPNG DEKI Only", data: "TP_NG_DEKI_ONLY" },
                { title: "TPNG With QAT", data: "TP_NG_WITH_QAT" },
                { title: "TP MECHA NG", data: "TP_M_NG" },
                {
                    title: "SH",
                    data: null,
                    orderable: false,
                    searchable: false,
                    render: (data, type, row) => {
                        const lot = (row.lotnumber || '').replace(/'/g, "\\'");
                        const keep = (row.keepsample || '').replace(/'/g, "\\'");
                        const status = (row.status || '').replace(/'/g, "\\'");
                        return (
                        '<button type="button" class="btn" id="btn_edit_qty" ' +
                        'style="color:white;background-color:#26648E;white-space:nowrap" ' +
                        `onclick="edit_qty_form('${lot}', '${keep}', '${status}')">` +
                        '<i class="fa-regular fa-square-plus"></i></button>'
                        );
                    }
                },
                {
                    title: "PREVIEW",
                    data: null,
                    orderable: false,
                    searchable: false,
                    render: (data, type, row) => {
                        const lot = (row.lotnumber || '').replace(/'/g, "\\'");
                        const keep = (row.keepsample || '').replace(/'/g, "\\'");
                        return '<div class="dropdown">' +
                            `<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" ` +
                            `onclick="load_lot_status('${lot}', '${keep}')" type="button" data-bs-toggle="dropdown" aria-expanded="false">` +
                            '<i class="fa fa-file-pdf"></i></button>' +
                            '<ul class="dropdown-menu">' +
                            `<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data('${lot}', '${keep}','pnashi')">View Pnashi NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data('${lot}', '${keep}','osng')">View OS NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data('${lot}', '${keep}','fta1')">View FT A1 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data('${lot}', '${keep}','fta2')">View FT A2 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data('${lot}', '${keep}','fta3')">View FT A3 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data('${lot}', '${keep}','fta4')">View FT A4 NG</a></li>` +
                            `<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data('${lot}', '${keep}','fta5')">View FT A5 NG</a></li>` +
                            '<li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>' +
                            '<li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>' +
                            '<li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>' +
                            '</ul></div>';
                    }
                }
            ],
            createdRow: function (row, data) {
                // Status pill
                const statusText = data?.status || '';
                if (typeof colorMapping === 'object' && colorMapping.hasOwnProperty(statusText)) {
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

                // Highlight special devices
                const cleanedDevices = Array.isArray(special_devices)
                    ? special_devices.map(it => (it.device || '').replace(/\s+/g, ''))
                    : [];
                const devicetext = (data.device || '').replace(/\s+/g, '');
                if (cleanedDevices.includes(devicetext)) {
                    const cell = $('td', row).eq(2);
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

                // Icon substitutions
                $('td', row).each(function () {
                    const val = ($(this).text() || '').trim();
                    if (val === 'N/A') {
                        $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                    } else if (val === 'DONE-GREEN') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                    } else if (val === 'DONE-RED') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                    } else if (val === 'PENDING') {
                        $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                    }
                });
            },
            drawCallback: function () {
                // Adjust column widths after the table is visible
                const inst = $('#mytbl2').DataTable();
                inst.columns.adjust();
                unload_spinner();
            }
        });

        $('#done-floor-filter').off('change.doneFloor').on('change.doneFloor', function () {
            $('#mytbl2').DataTable().page(0).draw('page');
        });
    }
    function get_shipping_status() {

        // Destroy existing instance (or use destroy: true in init)
        if ($.fn.DataTable.isDataTable('#mytbl3')) {
            $('#mytbl3').DataTable().destroy();
            $('#mytbl3').empty();
        }

        const table = $('#mytbl3').DataTable({
            destroy: true,                 // safe re-init
            serverSide: true,              // true lazy load
            processing: true,              // DataTables processing indicator
            deferRender: true,             // faster DOM handling
            scrollX: true,
            pageLength: 10,
            lengthMenu: [[10, 50, 100], [10, 50, 100]], // Revised by 13999
            order: [[4, 'desc']],          // DateAdded is the 5th column (index 4)
            ajax: {
                url: '../Loads/loadshipping.aspx/GetShipping',   // PageMethod endpoint
                type: 'POST',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                data: function (d) {
                    // Map DataTables request to your method params
                    const payload = {
                        start: d.start,
                        length: d.length,
                        search: d.search?.value || '',
                        // add optional filters here if you have UI inputs:
                        deviceFilter: $('#device-filter').val() || '',
                        pkgFilter: $('#package-filter').val() || '',
                        locationFilter: getFloorFilter('#shipping-floor-filter'),
                        startDate: $('#start-date').val() || '',
                        endDate: $('#end-date').val() || ''
                    };
                    return JSON.stringify(payload);
                },
                dataSrc: function (json) {
                    // For ASP.NET PageMethods, sometimes the payload is in json.d.
                    // json.d may be a stringified JSON or an object.
                    const payload = json?.d
                        ? (typeof json.d === 'string' ? JSON.parse(json.d) : json.d)
                        : json;

                    if (!payload || !Array.isArray(payload.data)) {
                        console.warn('Unexpected server payload:', json);
                        return [];
                    }

                    // Ensure DataTables sees totals at the top level (when it expects them)
                    json.recordsTotal = payload.recordsTotal ?? 0;
                    json.recordsFiltered = payload.recordsFiltered ?? payload.recordsTotal ?? 0;

                    return payload.data;
                },
                error: function (xhr, status, error) {
                    console.error('Error fetching data:', error, xhr?.responseText);
                    Swal.fire({
                        icon: "error",
                        title: "Error Occurred!",
                        text: xhr?.responseText || error,
                    });
                }
            },
            columns: [
                { title: "Status", data: "status" },
                {
                    title: "Lotnumber",
                    data: "lotnumber",
                    render: (d) => (d || '').toUpperCase()
                },
                {
                    title: "Device",
                    data: "device",
                    render: (d) => (d || '').toUpperCase()
                },
                { title: "Lot Type", data: "lot_type" },
                { title: "DateAdded", data: "dateadded" },
                { title: "PNASHING", data: "PNASHING" },
                { title: "OSNG", data: "OSNG" },
                { title: "FTA1 NG", data: "FT_A1_NG" },
                { title: "FTA2 NG", data: "FT_A2_NG" },
                { title: "FTA3 NG", data: "FT_A3_NG" },
                { title: "FTA4 NG", data: "FT_A4_NG" },
                { title: "FTA5 NG", data: "FT_A5_NG" },
                { title: "TPNG DEKI Only", data: "TP_NG_DEKI_ONLY" },
                { title: "TPNG With QAT", data: "TP_NG_WITH_QAT" },
                { title: "TP MECHA NG", data: "TP_M_NG" },
                {
                    title: "PREVIEW",
                    data: null,
                    orderable: false,
                    searchable: false,
                    render: function (data, type, row) {
                        const lot = (row.lotnumber || '').replace(/'/g, "\\'");
                        const keep = (row.keepsample || '').replace(/'/g, "\\'");
                        return '<div class="dropdown">'
                            + '<button class="btn dropdown-toggle" style="color:white;background-color:#26648E" '
                            + `onclick="load_lot_status('${lot}', '${keep}')" type="button" data-bs-toggle="dropdown" aria-expanded="false">`
                            + '<i class="fa fa-file-pdf"></i></button>'
                            + '<ul class="dropdown-menu">'
                            + `<li><a class="dropdown-item my-btn-1" onclick="view_pnashi_data('${lot}', '${keep}','pnashi')">View Pnashi NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-2" onclick="view_pnashi_data('${lot}', '${keep}','osng')">View OS NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-3" onclick="view_pnashi_data('${lot}', '${keep}','fta1')">View FT A1 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-4" onclick="view_pnashi_data('${lot}', '${keep}','fta2')">View FT A2 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-5" onclick="view_pnashi_data('${lot}', '${keep}','fta3')">View FT A3 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-6" onclick="view_pnashi_data('${lot}', '${keep}','fta4')">View FT A4 NG</a></li>`
                            + `<li><a class="dropdown-item my-btn-7" onclick="view_pnashi_data('${lot}', '${keep}','fta5')">View FT A5 NG</a></li>`
                            + '<li><a class="dropdown-item my-btn-8">View TP NG DEKI</a></li>'
                            + '<li><a class="dropdown-item my-btn-9">View TP NG with QAT</a></li>'
                            + '<li><a class="dropdown-item my-btn-10">View TP MECHA</a></li>'
                            + '</ul></div>';
                    }
                }
            ],
            createdRow: function (row, data) {
                // Status pill
                const statusText = data?.status || '';
                if (typeof colorMapping === 'object' && colorMapping.hasOwnProperty(statusText)) {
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

                // Highlight special devices
                const cleanedDevices = Array.isArray(special_devices)
                    ? special_devices.map(it => (it.device || '').replace(/\s+/g, ''))
                    : [];
                const devicetext = (data.device || '').replace(/\s+/g, '');
                if (cleanedDevices.includes(devicetext)) {
                    const cell = $('td', row).eq(2);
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

                // Icon substitutions
                $('td', row).each(function () {
                    const val = ($(this).text() || '').trim();
                    if (val === 'N/A') {
                        $(this).html('<i class="fa fa-minus" style="color:black; font-size: 200%"></i>');
                    } else if (val === 'DONE-GREEN') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:darkgreen; font-size: 200%"></i>');
                    } else if (val === 'DONE-RED') {
                        $(this).html('<i class="fa-solid fa-circle" style="color:crimson; font-size: 200%"></i>');
                    } else if (val === 'PENDING') {
                        $(this).html('<i class="fa-solid fa-circle-half-stroke" style="color:rgb(237, 120, 6); font-size: 200%"></i>');
                    }
                });
            },
            drawCallback: function () {
                unload_spinner();
            }
        });

    }

