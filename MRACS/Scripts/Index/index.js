// Added by 13999
// Function To Soft Delete Prio Lots
function removePrioLot() {

    $.ajax({
        type: "POST",
        url: "../Loads/loadshipping.aspx/RemovePrioLot",
        contentType: "application/json; charset=utf-8",
        data: JSON.stringify({
            lotnumber: selectedLotNumber
        }),
        success: function () {

            bootstrap.Modal.getInstance(
                document.getElementById('removePrioLotModal')
            ).hide();

            $('#tblShPrioLot').DataTable().ajax.reload(null, false);

            Swal.fire({
                icon: "success",
                title: "Removed PriLot Successfully"
            }).then(() => {
                location.reload();
            });

        },
        error: function () {
            Swal.fire({
                icon: "error",
                title: "Remove PrioLot Failed"
            }).then(() => {
                location.reload();
            });        }
    });
}

// Added By 13999
// Function To Show Logout Confirmation Modal Instead Of Auto Logout
function confirmLogout() {

    $.ajax({
        type: "POST",
        url: "index.aspx",
        data: {
            __EVENTTARGET: "logout"
        },
        success: function () {

            fname = "";
            lname = "";
            empno = "";
            department = "";
            clearDekiOverdueWarning();

            $('#txt_empno').text("Empno");
            $('#txt_name').text("Name");
            $('#txt_dept').text("Department");
            $('#btn_show_loginmodal').text("Login");
            $('#logoutModal').modal('hide');

            Swal.fire({
                icon: "info",
                title: "Logged out successfully"
            }).then(() => {
                sessionStorage.removeItem("toggleState");               // Added By 13999 Clear Saved Chart Visibility State
                $(".mychart").hide();                                   // Added By 13999 Hide All Charts Sfter Logout
                $("#flexSwitchCheckDefault").prop("checked", false);    // Added By 13999 Reset Chart Toggle Switch After Logout
                location.reload();
            });
        },
        error: function () {
            Swal.fire({
                icon: "error",
                title: "Logout Failed"
            });
        }
    });
}

// Added by 13999
// Function To Show Prio Lots Confirmation Modal Instead Of Auto Remove
var selectedLotNumber = '';
function showRemoveModal(lotnumber) {

    selectedLotNumber = lotnumber;
        $('#removeLotNumber').text(lotnumber);
        var modal = new bootstrap.Modal(
        document.getElementById('removePrioLotModal')
    );
    modal.show();
}
        
$(document).ready(function () {
        $(document).on('shown.bs.dropdown', '.dataTables_wrapper .dropdown', function (event) {
            var dropdown = $(this);
            var toggle = $(event.target);
            var menu = dropdown.children('.dropdown-menu');

            if (!menu.length || menu.data('floatingDropdown')) return;

            var placeholder = $('<span class="dropdown-menu-placeholder" aria-hidden="true"></span>')
                .css({ display: 'none' });
            menu.after(placeholder);
            menu.data('floatingDropdown', {
                parent: dropdown,
                placeholder: placeholder,
                toggle: toggle
            });
            $('body').append(menu);

            var toggleRect = toggle[0].getBoundingClientRect();
            var menuWidth = menu.outerWidth();
            var menuHeight = menu.outerHeight();
            var left = Math.max(8, Math.min(
                toggleRect.right - menuWidth,
                window.innerWidth - menuWidth - 8
            ));
            var top = toggleRect.bottom;

            if (top + menuHeight > window.innerHeight - 8) {
                top = Math.max(8, toggleRect.top - menuHeight);
            }

            menu.css({
                position: 'fixed',
                left: left + 'px',
                top: top + 'px',
                margin: 0,
                zIndex: 1080
            });
        });

        $(document).on('hidden.bs.dropdown', '.dataTables_wrapper .dropdown', function () {
            var dropdown = $(this);
            var menu = $('body > .dropdown-menu').filter(function () {
                var state = $(this).data('floatingDropdown');
                return state && state.parent[0] === dropdown[0];
            });
            var state = menu.data('floatingDropdown');

            if (!state) return;

            state.placeholder.after(menu);
            state.placeholder.remove();
            menu.removeData('floatingDropdown').removeAttr('style');
        });

        $(document).on('draw.dt', 'table.dataTable', function () {
            var table = $(this).DataTable();
            var visibleRows = table.rows({ page: 'current' }).count();
            $(this).closest('.dataTables_wrapper')
                .find('.dataTables_scrollBody')
                .toggleClass('single-row-result', visibleRows === 1);
        });


        var table = $('#mytbl4_wrapper').DataTable();

        // Custom filter function
        $.fn.dataTable.ext.search.push(function (settings, data, dataIndex) {
            var start = $('#start-date').val();
            var end = $('#end-date').val();
            var date = data[0]; // Assuming date is in the first column

            if (!start && !end) return true;

            var rowDate = new Date(date);
            var startDate = start ? new Date(start) : null;
            var endDate = end ? new Date(end) : null;

            if ((startDate && rowDate < startDate) || (endDate && rowDate > endDate)) {
                console.log("test");
                return false;

            }
            return true;
        });

        // Trigger filter on input change
        $('#start-date, #end-date').on('change', function () {
            table.draw();
        });
    });


    // Resolve downloads and evidence from the application root, including IIS virtual directories.
    var baseurl = new URL("../../", window.location.href).href;

    var empno;
    var fname;
    var lname;
    var process;
    var department;

    //lot data
    var lotqr;
    var pkg;
    var device;
    var lotno;

    var current_modal;
    var current_lotno;

    var selectedLotNumber = ''; //Added by 13999

    var p_deki;
    var p_xray;
    var p_sat;
    var p_decap;
    var osng_deki;
    var osng_xray;
    var osng_sat;
    var osng_decap;
    var fta1_deki;
    var fta1_sat;
    var fta1_decap;
    var fta2_deki;
    var fta2_sat;
    var fta2_decap;
    var fta3_deki;
    var fta3_sat;
    var fta3_decap;
    var fta4_deki;
    var fta4_sat;
    var fta4_decap;
    var fta5_deki;
    var fta5_sat;
    var fta5_decap;
    var tp_deki;
    var tp_sat;
    var tp_deki1;
    var tp_m_sat;

    // Revised By 13999
    // Added Chart Visibility Persistence And Login Validation
    $(document).ready(function () {

        // Game Removed By 13999

        var chartVisible = sessionStorage.getItem("toggleState") === "visible";

        // Added By 13999 - Hide Chart When No User Is Logged In
        if (typeof fname === 'undefined' || typeof lname === 'undefined') {
            chartVisible = false;
            sessionStorage.removeItem("toggleState");
        }

        $(".mychart").toggle(chartVisible);
        $("#flexSwitchCheckDefault").prop("checked", chartVisible);

        if (chartVisible) {
            setTimeout(renderVisibleCharts, 0);
        }

        $("#flexSwitchCheckDefault").change(function () {

            if (typeof fname === 'undefined' || typeof lname === 'undefined') {

                Swal.fire({
                    icon: "info",
                    title: "Uh-oh..",
                    text: "You need to login first to access this!"
                });

                $(this).prop("checked", false);

                sessionStorage.removeItem("toggleState");
                $(".mychart").hide();

                return false;
            }

            var chartVisible = $(this).is(':checked');

            $(".mychart").toggle(chartVisible);

            var toggleState = chartVisible ? "visible" : "hidden";

            sessionStorage.setItem("toggleState", toggleState);

            if (chartVisible) {
                setTimeout(renderVisibleCharts, 0);
            }

            $.ajax({
                type: "POST",
                async: false,
                url: "index.aspx/UpdateToggleState",
                data: JSON.stringify({ state: toggleState }),
                contentType: "application/json; charset=utf-8",
                dataType: "json"
            });
        });
    });

