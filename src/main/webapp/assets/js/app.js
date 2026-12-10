(function () {
    "use strict";

    // Stepper +/- cho o nhap so luong
    document.addEventListener("click", function (e) {
        var btn = e.target.closest("[data-qty-step]");
        if (!btn) {
            return;
        }
        var step = parseInt(btn.getAttribute("data-qty-step"), 10);
        var wrap = btn.closest(".qty-control");
        if (!wrap) {
            return;
        }
        var input = wrap.querySelector("input[type='number']");
        if (!input) {
            return;
        }
        var min = parseInt(input.getAttribute("min"), 10) || 1;
        var max = parseInt(input.getAttribute("max"), 10) || 9999;
        var current = parseInt(input.value, 10) || min;
        var next = Math.max(min, Math.min(max, current + step));
        input.value = next;
    });

    // Xem truoc anh khi Admin chon file upload hoac dan URL
    var imageFileInput = document.getElementById("imageFileInput");
    var imageUrlInput = document.getElementById("imageUrl");
    var imagePreview = document.getElementById("productImagePreview");
    if (imageFileInput && imagePreview) {
        imageFileInput.addEventListener("change", function () {
            if (this.files && this.files[0]) {
                var reader = new FileReader();
                reader.onload = function (ev) {
                    imagePreview.src = ev.target.result;
                };
                reader.readAsDataURL(this.files[0]);
            }
        });
    }
    if (imageUrlInput && imagePreview) {
        imageUrlInput.addEventListener("input", function () {
            var val = this.value.trim();
            if (val.indexOf("http://") === 0 || val.indexOf("https://") === 0) {
                imagePreview.src = val;
            }
        });
    }

    // Xac nhan truoc khi thuc hien thao tac xoa / huy
    document.addEventListener("submit", function (e) {
        var msg = e.target.getAttribute("data-confirm");
        if (msg && !window.confirm(msg)) {
            e.preventDefault();
        }
    });
})();
