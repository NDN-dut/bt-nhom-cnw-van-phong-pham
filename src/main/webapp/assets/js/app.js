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

    var categoryImagePicker = document.querySelector("[data-category-image]");
    if (categoryImagePicker) {
        var categoryInput = categoryImagePicker.querySelector("input[type='file']");
        var categoryImage = categoryImagePicker.querySelector("img");
        var removeCategoryImage = categoryImagePicker.querySelector("[name='removeImage']");
        var savedCategoryImage = categoryImage.src;
        var previewUrl;

        function updateCategoryPreview() {
            if (previewUrl) {
                URL.revokeObjectURL(previewUrl);
                previewUrl = null;
            }
            if (categoryInput.files[0]) {
                previewUrl = URL.createObjectURL(categoryInput.files[0]);
                categoryImage.src = previewUrl;
            } else {
                categoryImage.src = removeCategoryImage && removeCategoryImage.checked
                    ? categoryImage.dataset.placeholder : savedCategoryImage;
            }
        }

        categoryInput.addEventListener("change", function () {
            if (removeCategoryImage && categoryInput.files[0]) {
                removeCategoryImage.checked = false;
            }
            updateCategoryPreview();
        });
        if (removeCategoryImage) {
            removeCategoryImage.addEventListener("change", function () {
                if (removeCategoryImage.checked) {
                    categoryInput.value = "";
                }
                updateCategoryPreview();
            });
        }
    }

    var categorySlider = document.querySelector("[data-category-slider]");
    if (categorySlider) {
        var categoryTrack = categorySlider.querySelector("[data-category-track]");
        var previousCategory = categorySlider.querySelector("[data-category-step='-1']");
        var nextCategory = categorySlider.querySelector("[data-category-step='1']");
        var reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
        var categoryDrag = null;
        var suppressCategoryClick = false;

        function updateCategoryArrows() {
            var maximum = categoryTrack.scrollWidth - categoryTrack.clientWidth;
            previousCategory.disabled = categoryTrack.scrollLeft <= 1;
            nextCategory.disabled = categoryTrack.scrollLeft >= maximum - 1;
        }

        function layoutCategorySlider() {
            categorySlider.classList.remove("has-overflow");
            var overflows = categoryTrack.scrollWidth > categoryTrack.clientWidth + 1;
            categorySlider.classList.toggle("has-overflow", overflows);
            previousCategory.hidden = !overflows;
            nextCategory.hidden = !overflows;
            updateCategoryArrows();
        }

        function slideCategories(step) {
            var first = categoryTrack.firstElementChild;
            var second = first.nextElementSibling;
            if (second) {
                categoryTrack.scrollBy({
                    left: step * (second.offsetLeft - first.offsetLeft),
                    behavior: reducedMotion.matches ? "auto" : "smooth"
                });
            }
        }

        function finishCategoryDrag(event) {
            if (!categoryDrag || event.pointerId !== categoryDrag.pointerId) {
                return;
            }
            suppressCategoryClick = categoryDrag.active;
            categoryDrag = null;
            categoryTrack.classList.remove("is-dragging");
        }

        categoryTrack.addEventListener("pointerdown", function (event) {
            suppressCategoryClick = false;
            if (event.pointerType === "mouse" && event.button === 0 && categorySlider.classList.contains("has-overflow")) {
                categoryDrag = {
                    pointerId: event.pointerId,
                    startX: event.clientX,
                    startScroll: categoryTrack.scrollLeft,
                    active: false
                };
            }
        });

        categoryTrack.addEventListener("pointermove", function (event) {
            if (!categoryDrag || event.pointerId !== categoryDrag.pointerId) {
                return;
            }
            var offset = event.clientX - categoryDrag.startX;
            if (!categoryDrag.active) {
                if (Math.abs(offset) < 6) {
                    return;
                }
                categoryTrack.setPointerCapture(event.pointerId);
                categoryTrack.classList.add("is-dragging");
                categoryDrag.active = true;
            }
            categoryTrack.scrollLeft = categoryDrag.startScroll - offset;
            event.preventDefault();
        });

        categoryTrack.addEventListener("pointerup", finishCategoryDrag);
        categoryTrack.addEventListener("pointercancel", finishCategoryDrag);
        categoryTrack.addEventListener("lostpointercapture", finishCategoryDrag);
        categoryTrack.addEventListener("pointerleave", function (event) {
            if (categoryDrag && !categoryDrag.active) {
                finishCategoryDrag(event);
            }
        });
        categoryTrack.addEventListener("dragstart", function (event) { event.preventDefault(); });
        categoryTrack.addEventListener("click", function (event) {
            if (suppressCategoryClick && event.detail > 0) {
                event.preventDefault();
                suppressCategoryClick = false;
            }
        }, true);

        previousCategory.addEventListener("click", function () { slideCategories(-1); });
        nextCategory.addEventListener("click", function () { slideCategories(1); });
        categoryTrack.addEventListener("scroll", updateCategoryArrows, { passive: true });
        window.addEventListener("resize", layoutCategorySlider);
        layoutCategorySlider();
    }

    var storefront = document.querySelector(".site-header");
    if (storefront) {
        var disclosures = storefront.querySelectorAll(".storefront-disclosure");

        disclosures.forEach(function (details) {
            var summary = details.querySelector("summary");
            var hoverOpened = false;

            if (details.hasAttribute("data-storefront-hover")) {
                details.addEventListener("pointerenter", function (event) {
                    if (event.pointerType === "mouse" && !details.open) {
                        hoverOpened = true;
                        details.open = true;
                    }
                });
                details.addEventListener("pointerleave", function (event) {
                    if (event.pointerType === "mouse" && hoverOpened && !details.contains(document.activeElement)) {
                        details.open = false;
                    }
                });
                summary.addEventListener("click", function (event) {
                    if (hoverOpened && details.open) {
                        event.preventDefault();
                        hoverOpened = false;
                    }
                });
            }

            details.addEventListener("toggle", function () {
                if (!details.open) {
                    hoverOpened = false;
                    return;
                }
                disclosures.forEach(function (other) {
                    if (other !== details) {
                        other.open = false;
                    }
                });
                var search = details.querySelector("input[type='search']");
                if (search) {
                    search.focus();
                }
            });

            details.addEventListener("focusout", function (event) {
                if (!details.contains(event.relatedTarget) && !details.matches(":hover")) {
                    details.open = false;
                }
            });

            details.addEventListener("keydown", function (event) {
                if (event.key === "Escape" && details.open) {
                    event.preventDefault();
                    details.open = false;
                    summary.focus();
                }
            });
        });

        document.addEventListener("click", function (event) {
            disclosures.forEach(function (details) {
                if (!details.contains(event.target)) {
                    details.open = false;
                }
            });
        });
    }

    var cartDrawer = document.getElementById("cart-drawer");
    var cartLink = document.querySelector("[data-cart-open]");
    if (cartDrawer && cartLink && typeof cartDrawer.showModal === "function" && typeof window.fetch === "function") {
        var cartContent = cartDrawer.querySelector("[data-cart-content]");
        var cartStatus = cartDrawer.querySelector("[data-cart-status]");
        var cartError = cartDrawer.querySelector("[data-cart-error]");
        var cartLoading = cartDrawer.querySelector("[data-cart-loading]");
        var cartEndpoint = new URL(cartLink.href);
        var cartPending = false;
        cartEndpoint.searchParams.set("view", "drawer");
        cartLink.setAttribute("aria-controls", cartDrawer.id);
        cartLink.setAttribute("aria-haspopup", "dialog");
        cartLink.setAttribute("aria-expanded", "false");

        function showCart() {
            if (!cartDrawer.open) {
                cartDrawer.showModal();
                cartLink.setAttribute("aria-expanded", "true");
            }
        }

        function showCartMessage(error, success) {
            cartError.textContent = error;
            cartError.hidden = !error;
            cartStatus.textContent = error || success;
        }

        async function requestCart(fields, itemForm, submitter) {
            cartPending = true;
            cartContent.setAttribute("aria-busy", "true");
            cartLoading.hidden = Boolean(cartContent.firstElementChild);
            showCartMessage("", "");

            try {
                var response = await fetch(cartEndpoint, fields ? { method: "POST", body: fields } : {});
                if (!response.ok && response.status !== 409) {
                    throw new Error("Cart request failed");
                }
                var template = document.createElement("template");
                template.innerHTML = await response.text();
                var result = template.content.querySelector("[data-cart-result]");
                if (!result) {
                    throw new Error("Cart response missing");
                }

                var oldItems = cartContent.querySelector(".cart-drawer-items");
                var scrollTop = oldItems ? oldItems.scrollTop : 0;
                var restoreFocus = itemForm && itemForm.contains(document.activeElement);
                cartContent.replaceChildren(result);
                var items = cartContent.querySelector(".cart-drawer-items");
                if (items) {
                    items.scrollTop = scrollTop;
                }
                if (restoreFocus) {
                    var replacedForm = cartContent.querySelector('[data-cart-item="' + itemForm.dataset.cartItem + '"]');
                    var button = replacedForm && replacedForm.querySelector('button[value="' + submitter.value + '"]:enabled');
                    var nextFocus = button || (replacedForm && replacedForm.querySelector("button:enabled"))
                        || cartDrawer.querySelector(".cart-drawer-close");
                    nextFocus.focus({ preventScroll: true });
                }

                var quantity = result.dataset.cartResult;
                cartLink.querySelector(".storefront-count").textContent = quantity;
                cartLink.setAttribute("aria-label", "Giỏ hàng có " + quantity + " sản phẩm");
                cartDrawer.querySelector("[data-cart-count]").textContent = quantity;
                showCartMessage(result.dataset.errorMessage, result.dataset.successMessage);
            } catch (error) {
                showCartMessage("Không thể kết nối với giỏ hàng. Hãy đóng rồi mở lại để kiểm tra.", "");
            } finally {
                cartPending = false;
                cartLoading.hidden = true;
                cartContent.removeAttribute("aria-busy");
            }
        }

        cartLink.addEventListener("click", function (event) {
            if (event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) {
                return;
            }
            event.preventDefault();
            showCart();
            if (!cartPending) {
                requestCart();
            }
        });

        cartDrawer.addEventListener("close", function () {
            cartLink.setAttribute("aria-expanded", "false");
        });

        cartDrawer.addEventListener("click", function (event) {
            if (event.target === cartDrawer) {
                cartDrawer.close();
            }
            if (cartPending && event.target.closest(".cart-drawer-checkout")) {
                event.preventDefault();
            }
        });

        document.addEventListener("submit", function (event) {
            var form = event.target;
            var itemForm = form.matches("[data-cart-item]") ? form : null;
            if (!itemForm && !form.matches("[data-cart-add]")) {
                return;
            }

            var submitter = event.submitter;
            var fields = new URLSearchParams(new FormData(form));
            if (submitter && submitter.name) {
                fields.set(submitter.name, submitter.value);
            }
            if (!itemForm && fields.get("action") !== "add") {
                return;
            }

            event.preventDefault();
            showCart();
            if (!cartPending) {
                requestCart(fields, itemForm, submitter);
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
