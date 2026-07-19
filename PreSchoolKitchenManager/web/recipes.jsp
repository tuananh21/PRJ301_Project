<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Công thức Món ăn - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <c:set var="activePage" value="recipes" scope="request" />
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Định mức & Công thức Món ăn</h1>
                <p>Thiết lập định lượng nguyên liệu thô cần dùng cho 1 suất ăn của trẻ</p>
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
                <input type="hidden" name="action" value="recipe" />
                <div class="form-group" style="margin-bottom: 0;">
                    <label for="dishSelect">Chọn món ăn</label>
                    <select id="dishSelect" name="dishID" class="form-control" style="width: 300px;" onchange="this.form.submit()">
                        <c:forEach var="d" items="${dishes}">
                            <option value="${d.dishID}" ${d.dishID == selectedDishID ? 'selected' : ''}>
                                <c:out value="${d.dishName}" />
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <button type="submit" class="btn btn-secondary">Xem</button>
            </form>
        </div>

        <div class="card">
            <div class="card-header">
                <h2>Cấu hình nguyên liệu định mức cho món ăn</h2>
            </div>
            
            <form action="ingredients?action=recipe-save" method="post">
                <input type="hidden" name="dishID" value="${selectedDishID}" />
                
                <div class="table-container">
                    <table class="custom-table">
                        <thead>
                            <tr>
                                <th style="width: 80px;">Mã NL</th>
                                <th>Tên nguyên liệu</th>
                                <th>Đơn vị tính</th>
                                <th style="width: 250px;">Định lượng nguyên liệu thô / 1 suất trẻ</th>
                                <th>Ghi chú</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="i" items="${ingredients}">
                                <c:set var="rKey" value="${i.ingredientID}" />
                                <c:set var="qtyVal" value="${recipeMap[rKey].qtyPerServing}" />
                                <tr>
                                    <td><c:out value="${i.ingredientID}" /></td>
                                    <td><strong><c:out value="${i.ingredientName}" /></strong></td>
                                    <td><span class="badge badge-info"><c:out value="${i.unit}" /></span></td>
                                    <td>
                                        <div style="display: flex; align-items: center; gap: 0.5rem;">
                                            <input type="number" step="0.001" name="qty_${i.ingredientID}" class="form-control" 
                                                   value="${qtyVal != null ? qtyVal : ''}" placeholder="0.00" style="text-align: right; width: 140px;" />
                                            <span><c:out value="${i.unit}" /></span>
                                        </div>
                                    </td>
                                    <td style="font-size: 0.8rem; color: var(--text-secondary);">
                                        <c:choose>
                                            <c:when test="${qtyVal != null && qtyVal > 0}">
                                                Đang sử dụng trong món ăn
                                            </c:when>
                                            <c:otherwise>
                                                Chưa định lượng (Để trống hoặc điền 0 nếu không dùng)
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty ingredients}">
                                <tr>
                                    <td colspan="5" style="text-align: center; color: var(--text-secondary);">
                                        Chưa có nguyên liệu nào trong hệ thống để lập công thức. Vui lòng khai báo nguyên liệu trước.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
                
                <c:if test="${not empty ingredients}">
                    <div style="margin-top: 1.5rem; text-align: right;">
                        <button type="submit" class="btn btn-primary">Lưu công thức</button>
                    </div>
                </c:if>
            </form>
        </div>
    </div>
</body>
</html>
