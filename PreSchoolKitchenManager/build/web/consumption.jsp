<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Tiêu thụ Nguyên liệu - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
    <link rel="stylesheet" href="css/datepicker.css">
    <script src="js/datepicker.js"></script>
</head>
<body>
    <c:set var="activePage" value="consumption" scope="request" />
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Tiêu thụ Nguyên liệu mỗi ngày</h1>
                <p>Xem lượng nguyên liệu ước tính dựa trên suất ăn và cập nhật lượng thực tế đã dùng để trừ kho</p>
            </div>
        </div>

        <c:if test="${not empty sessionScope.toastMsg}">
            <div class="toast-container">
                <c:out value="${sessionScope.toastMsg}" />
                <% session.removeAttribute("toastMsg"); %>
            </div>
        </c:if>

        <div class="card" style="margin-bottom: 1.5rem;">
            <form action="ingredients" method="get" style="display: flex; gap: 1rem; align-items: flex-end;">
                <input type="hidden" name="action" value="list" />
                <div class="form-group" style="margin-bottom: 0;">
                    <label for="dateSelect">Ngày tiêu thụ</label>
                    <input type="text" id="dateSelect" name="date" class="form-control datepicker-input" style="width: 200px;" placeholder="ngày/tháng/năm" value="<fmt:formatDate value="${date}" pattern="dd/MM/yyyy" />" onchange="this.form.submit()" />
                </div>
                <button type="submit" class="btn btn-secondary">Xem</button>
            </form>
        </div>

        <div class="card">
            <div class="card-header">
                <h2>Bảng định lượng nguyên liệu thô ngày <c:out value="${date}" /></h2>
            </div>
            
            <form action="ingredients?action=consumption-save" method="post">
                <input type="hidden" name="date" value="${date}" />
                
                <div class="table-container">
                    <table class="custom-table">
                        <thead>
                            <tr>
                                <th>Nguyên liệu</th>
                                <th>Đơn vị</th>
                                <th style="text-align: right; width: 150px;">Tồn kho hiện tại</th>
                                <th style="text-align: right; width: 180px; background-color: #f1f5f9;">Lượng ước tính cần</th>
                                <th style="width: 220px;">Lượng thực tế đã dùng</th>
                                <th>Tình trạng cảnh báo kho</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="dc" items="${consumptionList}">
                                <c:set var="isLowStock" value="${dc.ingredient.stockQty < dc.estimatedQty}" />
                                <tr>
                                    <td><strong><c:out value="${dc.ingredient.ingredientName}" /></strong></td>
                                    <td><span class="badge badge-info"><c:out value="${dc.ingredient.unit}" /></span></td>
                                    <td style="text-align: right; font-weight: 600;">
                                        <fmt:formatNumber value="${dc.ingredient.stockQty}" maxFractionDigits="2" />
                                    </td>
                                    <td style="text-align: right; font-weight: 700; background-color: #f8fafc; color: var(--primary-color);">
                                        <input type="hidden" name="est_${dc.ingredientID}" value="${dc.estimatedQty}" />
                                        <fmt:formatNumber value="${dc.estimatedQty}" maxFractionDigits="3" />
                                    </td>
                                    <td>
                                        <div style="display: flex; align-items: center; gap: 0.5rem;">
                                            <input type="number" step="0.001" name="act_${dc.ingredientID}" class="form-control" 
                                                   value="${dc.actualQtyUsed > 0 ? dc.actualQtyUsed : ''}" placeholder="0.00" style="text-align: right; width: 130px;" />
                                            <span><c:out value="${dc.ingredient.unit}" /></span>
                                        </div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${dc.estimatedQty > 0}">
                                                <c:choose>
                                                    <c:when test="${isLowStock}">
                                                        <span class="badge badge-danger">Thiếu nguyên liệu</span>
                                                        (Thiếu: <fmt:formatNumber value="${dc.estimatedQty - dc.ingredient.stockQty}" maxFractionDigits="3"/> <c:out value="${dc.ingredient.unit}"/>)
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-success">Đủ nguyên liệu</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-info">Không sử dụng</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty consumptionList}">
                                <tr>
                                    <td colspan="6" style="text-align: center; color: var(--text-secondary);">
                                        Không tìm thấy dữ liệu nguyên liệu nào.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
                
                <c:if test="${not empty consumptionList}">
                    <div style="margin-top: 1.5rem; text-align: right;">
                        <button type="submit" class="btn btn-primary">Lưu & Trừ kho tiêu thụ</button>
                    </div>
                </c:if>
            </form>
        </div>
    </div>
</body>
</html>
