<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Kho Nguyên liệu - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
    <link rel="stylesheet" href="css/datepicker.css">
    <script src="js/datepicker.js"></script>
</head>
<body>
    <c:set var="activePage" value="ingredients" scope="request" />
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Quản lý Kho Nguyên liệu</h1>
                <p>Theo dõi danh mục, tồn kho và các đợt nhập kho nguyên liệu thực phẩm</p>
            </div>
        </div>

        <c:if test="${not empty sessionScope.toastMsg}">
            <div class="toast-container">
                <c:out value="${sessionScope.toastMsg}" />
                <% session.removeAttribute("toastMsg"); %>
            </div>
        </c:if>

        <div class="grid-2-cols">
            <!-- Left Column: Inventory List & Import History -->
            <div style="display: flex; flex-direction: column; gap: 1.5rem;">
                <!-- Ingredient Stock Table -->
                <div class="card">
                    <div class="card-header">
                        <h2>Danh mục nguyên liệu tồn kho</h2>
                    </div>
                    <div class="table-container">
                        <table class="custom-table">
                            <thead>
                                <tr>
                                    <th style="width: 60px;">Mã</th>
                                    <th>Tên nguyên liệu</th>
                                    <th>Đơn vị tính</th>
                                    <th style="text-align: right; width: 120px;">Số lượng tồn</th>
                                    <th style="text-align: right; width: 150px;">Đơn giá bình quân</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="i" items="${ingredients}">
                                    <tr>
                                        <td><c:out value="${i.ingredientID}" /></td>
                                        <td><strong><c:out value="${i.ingredientName}" /></strong></td>
                                        <td><span class="badge badge-info"><c:out value="${i.unit}" /></span></td>
                                        <td style="text-align: right; font-weight: 600; color: ${i.stockQty <= 5.0 ? 'var(--danger-color)' : 'var(--text-primary)'};">
                                            <fmt:formatNumber value="${i.stockQty}" maxFractionDigits="2" />
                                        </td>
                                        <td style="text-align: right;">
                                            <fmt:formatNumber value="${i.pricePerUnit}" type="currency" currencySymbol="đ" maxFractionDigits="0" />
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty ingredients}">
                                    <tr>
                                        <td colspan="5" style="text-align: center; color: var(--text-secondary);">
                                            Kho chưa có nguyên liệu nào.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Import Log Table -->
                <div class="card">
                    <div class="card-header">
                        <h2>Lịch sử nhập kho nguyên liệu</h2>
                    </div>
                    <div class="table-container">
                        <table class="custom-table">
                            <thead>
                                <tr>
                                    <th>Ngày nhập</th>
                                    <th>Tên nguyên liệu</th>
                                    <th style="text-align: right;">Số lượng</th>
                                    <th style="text-align: right;">Đơn giá nhập</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="imp" items="${imports}">
                                    <tr>
                                        <td><strong><fmt:formatDate value="${imp.importDate}" pattern="dd/MM/yyyy" /></strong></td>
                                        <td><strong><c:out value="${imp.ingredient.ingredientName}" /></strong></td>
                                        <td style="text-align: right;">
                                            <fmt:formatNumber value="${imp.quantity}" maxFractionDigits="2" /> <c:out value="${imp.ingredient.unit}" />
                                        </td>
                                        <td style="text-align: right;">
                                            <fmt:formatNumber value="${imp.price}" type="currency" currencySymbol="đ" maxFractionDigits="0" />
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty imports}">
                                    <tr>
                                        <td colspan="4" style="text-align: center; color: var(--text-secondary);">
                                            Chưa có đợt nhập kho nào được ghi nhận.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- Right Column: Import Forms -->
            <div style="display: flex; flex-direction: column; gap: 1.5rem;">
                <!-- Form 1: Add Stock Import -->
                <div class="card">
                    <div class="card-header">
                        <h2>Nhập thêm kho nguyên liệu</h2>
                    </div>
                    <form action="ingredients?action=import" method="post">
                        <div class="form-group">
                            <label for="ingSelect">Nguyên liệu</label>
                            <select id="ingSelect" name="ingredientID" class="form-control" required>
                                <option value="">-- Chọn nguyên liệu --</option>
                                <c:forEach var="i" items="${ingredients}">
                                    <option value="${i.ingredientID}"><c:out value="${i.ingredientName}" /> (<c:out value="${i.unit}" />)</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="impDate">Ngày nhập</label>
                              <input type="text" id="impDate" name="importDate" class="form-control datepicker-input" required placeholder="ngày/tháng/năm" value="<%= new java.text.SimpleDateFormat("dd/MM/yyyy").format(new java.util.Date()) %>" />
                        </div>
                        <div class="form-group">
                            <label for="impQty">Số lượng nhập</label>
                            <input type="number" step="0.01" id="impQty" name="quantity" class="form-control" required placeholder="Ví dụ: 10.5" />
                        </div>
                        <div class="form-group">
                            <label for="impPrice">Đơn giá nhập (đ/Đơn vị)</label>
                            <input type="number" step="1" id="impPrice" name="price" class="form-control" required placeholder="Ví dụ: 15000" />
                        </div>
                        <button type="submit" class="btn btn-primary" style="width: 100%;">Lưu phiếu nhập</button>
                    </form>
                </div>

                <!-- Form 2: Register New Ingredient Type -->
                <div class="card">
                    <div class="card-header">
                        <h2>Khai báo nguyên liệu mới</h2>
                    </div>
                    <form action="ingredients?action=add" method="post">
                        <div class="form-group">
                            <label for="newName">Tên nguyên liệu</label>
                            <input type="text" id="newName" name="ingredientName" class="form-control" required placeholder="Ví dụ: Rau bắp cải" />
                        </div>
                        <div class="form-group">
                            <label for="newUnit">Đơn vị tính</label>
                            <input type="text" id="newUnit" name="unit" class="form-control" required placeholder="Ví dụ: kg, quả, lít, hộp" />
                        </div>
                        <input type="hidden" name="stockQty" value="0.0" />
                        <input type="hidden" name="pricePerUnit" value="0.0" />
                        <button type="submit" class="btn btn-secondary" style="width: 100%;">Thêm vào danh mục</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
