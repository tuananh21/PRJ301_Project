<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Phụ huynh - Báo Nghỉ & Chuyên Cần</title>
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
                <h1>Báo nghỉ & Theo dõi ăn uống của con</h1>
                <p>Quản lý lịch học, báo nghỉ và xem lịch sử các ngày con ăn cơm tại trường</p>
            </div>
        </div>

        <c:if test="${not empty sessionScope.toastMsg}">
            <div class="toast-container">
                <c:out value="${sessionScope.toastMsg}" />
                <% session.removeAttribute("toastMsg"); %>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty children}">
                <div class="card" style="text-align: center; padding: 3rem;">
                    <p style="color: var(--text-secondary);">Bạn chưa được liên kết với bất kỳ học sinh nào trên hệ thống. Vui lòng liên hệ Admin để gán tài khoản phụ huynh.</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="card" style="margin-bottom: 1.5rem;">
                    <form action="attendance" method="get" style="display: flex; gap: 1rem; align-items: flex-end;">
                        <input type="hidden" name="action" value="view" />
                        <div class="form-group" style="margin-bottom: 0;">
                            <label for="childSelect">Chọn con</label>
                            <select id="childSelect" name="studentID" class="form-control" style="width: 250px;" onchange="this.form.submit()">
                                <c:forEach var="s" items="${children}">
                                    <option value="${s.studentID}" ${s.studentID == selectedStudentID ? 'selected' : ''}>
                                        <c:out value="${s.studentName}" /> - <c:out value="${s.clazz.className}" />
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-secondary">Xem</button>
                    </form>
                </div>

                <div class="grid-2-cols">
                    <!-- Column 1: Historical details of meals/attendance -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Lịch sử đi học & Ăn uống của con</h2>
                        </div>
                        <div class="table-container">
                            <table class="custom-table">
                                <thead>
                                    <tr>
                                        <th>Ngày</th>
                                        <th>Trạng thái đi học</th>
                                        <th>Tính phí suất ăn</th>
                                        <th>Báo nghỉ lúc</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="h" items="${history}">
                                        <tr>
                                            <td><strong><fmt:formatDate value="${h.date}" pattern="dd/MM/yyyy" /></strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${h.absent}">
                                                        <span class="badge badge-danger">Nghỉ học</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-success">Có đi học</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${h.absent}">
                                                        <c:choose>
                                                            <c:when test="${h.excused}">
                                                                <span class="badge badge-success">Không tính phí</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge badge-danger">Vẫn tính phí</span> (Báo muộn/Không phép)
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-info">Có tính phí</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:out value="${h.reportedAt != null ? h.reportedAt : 'Không có'}" />
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty history}">
                                        <tr>
                                            <td colspan="4" style="text-align: center; color: var(--text-secondary);">
                                                Chưa có lịch sử điểm danh của trẻ.
                                            </td>
                                        </tr>
                                    </c:if>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- Column 2: Form to report absence -->
                    <div class="card">
                        <div class="card-header">
                            <h2>Báo nghỉ học hôm nay / tương lai</h2>
                        </div>
                        <form action="attendance?action=report-parent" method="post">
                            <input type="hidden" name="studentID" value="${selectedStudentID}" />
                            
                            <div class="form-group">
                                <label for="dateAbs">Ngày xin nghỉ</label>
                                <input type="text" id="dateAbs" name="date" class="form-control datepicker-input" placeholder="ngày/tháng/năm (vd: 20/07/2026)" pattern="\d{1,2}/\d{1,2}/\d{4}" required />
                            </div>
                            
                            <div style="background-color: #fffbeb; border: 1px solid #fde68a; border-radius: var(--radius-sm); padding: 0.75rem; font-size: 0.8rem; color: #b45309; margin-bottom: 1.25rem; line-height: 1.4;">
                                <strong>Quy định của trường:</strong>
                                <ul style="margin-left: 1.25rem; margin-top: 0.25rem;">
                                    <li>Báo nghỉ <strong>trước 7:00 sáng</strong> hàng ngày sẽ <strong>KHÔNG</strong> tính tiền ăn hôm đó.</li>
                                    <li>Báo sau 7:00 sáng hoặc báo muộn thì vẫn chuẩn bị suất ăn và phụ huynh <strong>vẫn phải trả tiền ăn</strong> ngày hôm đó.</li>
                                </ul>
                            </div>
                            
                            <button type="submit" class="btn btn-primary" style="width: 100%;">Gửi báo nghỉ</button>
                        </form>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</body>
</html>
