// ==========================================
// VANILLA JAVASCRIPT DATEPICKER IMPLEMENTATION
// ==========================================
document.addEventListener("DOMContentLoaded", function () {
    let activeInput = null;
    let currentMonth = new Date().getMonth();
    let currentYear = new Date().getFullYear();

    // Create the datepicker container dynamically
    const picker = document.createElement("div");
    picker.className = "datepicker-container";
    document.body.appendChild(picker);

    // Render calendar helper
    function renderCalendar(year, month) {
        picker.innerHTML = "";

        // Header (Month/Year selector and nav buttons)
        const header = document.createElement("div");
        header.className = "datepicker-header";

        const prevBtn = document.createElement("button");
        prevBtn.type = "button";
        prevBtn.innerHTML = "&lt;";
        prevBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            currentMonth--;
            if (currentMonth < 0) {
                currentMonth = 11;
                currentYear--;
            }
            renderCalendar(currentYear, currentMonth);
        });

        const title = document.createElement("span");
        title.className = "datepicker-title";
        title.innerText = `Tháng ${month + 1} / ${year}`;

        const nextBtn = document.createElement("button");
        nextBtn.type = "button";
        nextBtn.innerHTML = "&gt;";
        nextBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            currentMonth++;
            if (currentMonth > 11) {
                currentMonth = 0;
                currentYear++;
            }
            renderCalendar(currentYear, currentMonth);
        });

        header.appendChild(prevBtn);
        header.appendChild(title);
        header.appendChild(nextBtn);
        picker.appendChild(header);

        // Weekdays row
        const weekdays = document.createElement("div");
        weekdays.className = "datepicker-weekdays";
        const daysLabel = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"];
        daysLabel.forEach(label => {
            const div = document.createElement("div");
            div.innerText = label;
            weekdays.appendChild(div);
        });
        picker.appendChild(weekdays);

        // Days grid
        const daysGrid = document.createElement("div");
        daysGrid.className = "datepicker-days";

        // First day of the month
        const firstDayIndex = (new Date(year, month, 1).getDay() + 6) % 7; // Align to Monday index 0
        const totalDays = new Date(year, month + 1, 0).getDate();

        // Empty cells before first day
        for (let i = 0; i < firstDayIndex; i++) {
            const emptyCell = document.createElement("div");
            emptyCell.className = "datepicker-day empty";
            daysGrid.appendChild(emptyCell);
        }

        // Current value of the input for highlight
        let selectedDay = null;
        let selectedMonth = null;
        let selectedYear = null;
        if (activeInput && activeInput.value) {
            const parts = activeInput.value.split("/");
            if (parts.length === 3) {
                selectedDay = parseInt(parts[0], 10);
                selectedMonth = parseInt(parts[1], 10) - 1;
                selectedYear = parseInt(parts[2], 10);
            }
        }

        const today = new Date();

        // Render days
        for (let d = 1; d <= totalDays; d++) {
            const dayCell = document.createElement("div");
            dayCell.className = "datepicker-day";
            dayCell.innerText = d;

            // Mark today
            if (d === today.getDate() && month === today.getMonth() && year === today.getFullYear()) {
                dayCell.classList.add("today");
            }

            // Mark selected
            if (d === selectedDay && month === selectedMonth && year === selectedYear) {
                dayCell.classList.add("selected");
            }

            // Click event for selecting day
            dayCell.addEventListener("click", function (e) {
                e.stopPropagation();
                if (activeInput) {
                    const dayStr = String(d).padStart(2, '0');
                    const monthStr = String(month + 1).padStart(2, '0');
                    activeInput.value = `${dayStr}/${monthStr}/${year}`;
                    
                    // Trigger native change event so onchange handlers in JSPs execute immediately
                    const event = new Event('change', { bubbles: true });
                    activeInput.dispatchEvent(event);
                }
                hidePicker();
            });

            daysGrid.appendChild(dayCell);
        }

        picker.appendChild(daysGrid);
    }

    function showPicker(input) {
        activeInput = input;
        
        // Parse date from input value if present, to initialize calendar view month/year
        if (input.value) {
            const parts = input.value.split("/");
            if (parts.length === 3) {
                const day = parseInt(parts[0], 10);
                const month = parseInt(parts[1], 10) - 1;
                const year = parseInt(parts[2], 10);
                if (!isNaN(day) && !isNaN(month) && !isNaN(year)) {
                    currentMonth = month;
                    currentYear = year;
                }
            }
        } else {
            const today = new Date();
            currentMonth = today.getMonth();
            currentYear = today.getFullYear();
        }

        renderCalendar(currentYear, currentMonth);

        // Position picker directly below input element
        const rect = input.getBoundingClientRect();
        const scrollTop = window.pageYOffset || document.documentElement.scrollTop;
        const scrollLeft = window.pageXOffset || document.documentElement.scrollLeft;

        picker.style.top = `${rect.bottom + scrollTop + 4}px`;
        picker.style.left = `${rect.left + scrollLeft}px`;
        picker.style.display = "block";
    }

    function hidePicker() {
        picker.style.display = "none";
        activeInput = null;
    }

    // Attach event listeners to all target elements
    function initDatePicker() {
        const inputs = document.querySelectorAll(".datepicker-input");
        inputs.forEach(input => {
            // Prevent standard key typings if user wants to strictly select, or let them type
            // Adding autocomplete="off" is helpful
            input.setAttribute("autocomplete", "off");

            input.addEventListener("focus", function () {
                showPicker(this);
            });

            input.addEventListener("click", function (e) {
                e.stopPropagation();
                showPicker(this);
            });
        });
    }

    // Init initially
    initDatePicker();

    // Re-init when dynamic content or modal renders (mutation fallback)
    const observer = new MutationObserver(initDatePicker);
    observer.observe(document.body, { childList: true, subtree: true });

    // Hide calendar when clicking outside
    document.addEventListener("click", function (e) {
        if (activeInput && !picker.contains(e.target) && e.target !== activeInput) {
            hidePicker();
        }
    });

    // Handle viewport resize or scroll to reposition active picker
    window.addEventListener("scroll", function () {
        if (activeInput && picker.style.display === "block") {
            const rect = activeInput.getBoundingClientRect();
            const scrollTop = window.pageYOffset || document.documentElement.scrollTop;
            picker.style.top = `${rect.bottom + scrollTop + 4}px`;
        }
    });
});
