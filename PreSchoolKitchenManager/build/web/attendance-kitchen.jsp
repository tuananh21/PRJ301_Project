<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Báo cáo Suất ăn - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
    <link rel="stylesheet" href="css/datepicker.css">
    <script src="js/datepicker.js"></script>
</head>
<body>
    <c:set var="activePage" value="attendance" scope="request" />
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Báo cáo lượng Suất ăn chi tiết</h1>
                <p>Số lượng trẻ đi học thực tế để chuẩn bị định lượng nấu ăn phù hợp</p>
            </div>
        </div>

        <div class="card" style="margin-bottom: 1.5rem;">
            <form action="attendance" method="get" style="display: flex; gap: 1rem; align-items: flex-end;">
                <input type="hidden" name="action" value="view" />
                <div class="form-group" style="margin-bottom: 0;">
                    <label for="dateSelect">Ngày xem báo cáo</label>
                    <input type="text" id="dateSelect" name="date" class="form-control datepicker-input" style="width: 200px;" placeholder="ngày/tháng/năm" value="<fmt:formatDate value="${date}" pattern="dd/MM/yyyy" />" onchange="this.form.submit()" />
                </div>
                <button type="submit" class="btn btn-secondary">Xem</button>
            </form>
        </div>

        <div class="grid-container">
            <!-- Portions Summary Table -->
            <div class="card">
                <div class="card-header">
                    <h2>Danh sách suất ăn cần nấu theo lớp</h2>
                </div>
                <div class="table-container">
                    <table class="custom-table">
                        <thead>
                            <tr>
                                <th>Lớp học</th>
                                <th>Độ tuổi</th>
                                <th style="text-align: right; width: 140px;">Sĩ số lớp</th>
                                <th style="text-align: right; width: 180px;">Học sinh nghỉ hợp lệ</th>
                                <th style="text-align: right; width: 180px; background-color: #f1f5f9;">Suất ăn cần nấu</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:set var="totalSt" value="0" />
                            <c:set var="totalEx" value="0" />
                            <c:set var="totalPortions" value="0" />
                            
                            <c:set var="nurseryPortions" value="0" />
                            <c:set var="kingerPortions" value="0" />
                            
                            <c:forEach var="c" items="${portionCounts}">
                                <c:set var="totalSt" value="${totalSt + c.totalStudents}" />
                                <c:set var="totalEx" value="${totalEx + c.excusedAbsences}" />
                                <c:set var="totalPortions" value="${totalPortions + c.portionsToCook}" />
                                
                                <c:choose>
                                    <c:when test="${c.groupID == 1}">
                                        <c:set var="nurseryPortions" value="${nurseryPortions + c.portionsToCook}" />
                                    </c:when>
                                    <c:otherwise>
                                        <c:set var="kingerPortions" value="${kingerPortions + c.portionsToCook}" />
                                    </c:otherwise>
                                </c:choose>
                                
                                <tr>
                                    <td><strong><c:out value="${c.className}" /></strong></td>
                                    <td><c:out value="${c.groupName}" /></td>
                                    <td style="text-align: right;"><c:out value="${c.totalStudents}" /></td>
                                    <td style="text-align: right; color: var(--success-color);"><c:out value="${c.excusedAbsences}" /></td>
                                    <td style="text-align: right; font-weight: 700; background-color: #f8fafc;"><c:out value="${c.portionsToCook}" /></td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty portionCounts}">
                                <tr>
                                    <td colspan="5" style="text-align: center; color: var(--text-secondary);">
                                        Không có dữ liệu lớp học nào.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                        <c:if test="${not empty portionCounts}">
                            <tfoot>
                                <tr style="font-weight: 700; background-color: #f1f5f9;">
                                    <td colspan="2">Tổng cộng toàn trường</td>
                                    <td style="text-align: right;"><c:out value="${totalSt}" /></td>
                                    <td style="text-align: right; color: var(--success-color);"><c:out value="${totalEx}" /></td>
                                    <td style="text-align: right; color: var(--primary-color);"><c:out value="${totalPortions}" /></td>
                                </tr>
                            </tfoot>
                        </c:if>
                    </table>
                </div>
            </div>

            <!-- Grand Totals per Age Group for Kitchen -->
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 1.5rem;">
                <div class="card" style="border-left: 4px solid var(--primary-color);">
                    <p style="color: var(--text-secondary); font-size: 0.85rem; font-weight: 600; text-transform: uppercase;">Nhóm Nhà trẻ (12 - 36 tháng)</p>
                    <h2 style="font-size: 2.25rem; font-weight: 800; color: var(--primary-color); margin-top: 0.5rem;"><c:out value="${nurseryPortions}" /> <span style="font-size: 1rem; font-weight: 500; color: var(--text-secondary);">suất ăn</span></h2>
                    <p style="color: var(--text-secondary); font-size: 0.8rem; margin-top: 0.5rem;">Áp dụng Thực đơn lớp nhà trẻ.</p>
                </div>
                <div class="card" style="border-left: 4px solid var(--success-color);">
                    <p style="color: var(--text-secondary); font-size: 0.85rem; font-weight: 600; text-transform: uppercase;">Nhóm Mẫu giáo (3 - 6 tuổi)</p>
                    <h2 style="font-size: 2.25rem; font-weight: 800; color: var(--success-color); margin-top: 0.5rem;"><c:out value="${kingerPortions}" /> <span style="font-size: 1rem; font-weight: 500; color: var(--text-secondary);">suất ăn</span></h2>
                    <p style="color: var(--text-secondary); font-size: 0.8rem; margin-top: 0.5rem;">Áp dụng Thực đơn lớp mẫu giáo.</p>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
