<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Điểm danh lớp học - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
    <link rel="stylesheet" href="css/datepicker.css">
    <script src="js/datepicker.js"></script>
    <script>
        function toggleExcused(studentID) {
            var absentRadio = document.getElementById("absent_" + studentID);
            var excusedCheckbox = document.getElementById("excused_" + studentID);
            if (absentRadio && absentRadio.checked) {
                excusedCheckbox.disabled = false;
            } else {
                excusedCheckbox.disabled = true;
                excusedCheckbox.checked = false;
            }
        }
    </script>
</head>
<body>
    <c:set var="activePage" value="attendance" scope="request" />
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Điểm danh lớp học</h1>
                <p>Cập nhật thông tin đi học hoặc báo nghỉ của học sinh trong ngày</p>
            </div>
        </div>

        <c:if test="${not empty sessionScope.toastMsg}">
            <div class="toast-container">
                <c:out value="${sessionScope.toastMsg}" />
                <% session.removeAttribute("toastMsg"); %>
            </div>
        </c:if>

        <div class="card" style="margin-bottom: 1.5rem;">
            <form action="attendance" method="get" style="display: flex; gap: 1rem; align-items: flex-end; flex-wrap: wrap;">
                <input type="hidden" name="action" value="view" />
                <div class="form-group" style="margin-bottom: 0;">
                    <label for="classSelect">Lớp học</label>
                    <select id="classSelect" name="classID" class="form-control" style="width: 220px;" onchange="this.form.submit()">
                        <c:forEach var="c" items="${classes}">
                            <option value="${c.classID}" ${c.classID == selectedClassID ? 'selected' : ''}>
                                <c:out value="${c.className}" /> (${c.ageGroup.groupName})
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group" style="margin-bottom: 0;">
                    <label for="dateSelect">Ngày điểm danh</label>
                    <input type="text" id="dateSelect" name="date" class="form-control datepicker-input" style="width: 180px;" placeholder="ngày/tháng/năm" value="<fmt:formatDate value="${date}" pattern="dd/MM/yyyy" />" onchange="this.form.submit()" />
                </div>
                <button type="submit" class="btn btn-secondary">Xem</button>
            </form>
        </div>

        <div class="card">
            <div class="card-header">
                <h2>Danh sách học sinh</h2>
            </div>
            
            <form action="attendance?action=save-teacher" method="post">
                <input type="hidden" name="classID" value="${selectedClassID}" />
                <input type="hidden" name="date" value="${date}" />
                
                <div class="table-container">
                    <table class="custom-table">
                        <thead>
                            <tr>
                                <th style="width: 80px;">Mã HS</th>
                                <th>Học sinh</th>
                                <th>Trạng thái đi học</th>
                                <th>Có phép (Báo trước 7h sáng)</th>
                                <th>Chi tiết báo nghỉ</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="att" items="${attendanceList}">
                                <tr>
                                    <td><c:out value="${att.studentID}" /></td>
                                    <td><strong><c:out value="${att.student.studentName}" /></strong></td>
                                    <td>
                                        <div style="display: flex; gap: 1rem;">
                                            <label class="checkbox-item">
                                                <input type="radio" id="present_${att.studentID}" name="status_${att.studentID}" value="present" 
                                                       ${not att.absent ? 'checked' : ''} onchange="toggleExcused(${att.studentID})" />
                                                Đi học
                                            </label>
                                            <label class="checkbox-item">
                                                <input type="radio" id="absent_${att.studentID}" name="status_${att.studentID}" value="absent" 
                                                       ${att.absent ? 'checked' : ''} onchange="toggleExcused(${att.studentID})" />
                                                Nghỉ học
                                            </label>
                                        </div>
                                    </td>
                                    <td>
                                        <input type="checkbox" id="excused_${att.studentID}" name="excused_${att.studentID}" value="true" 
                                               ${att.excused ? 'checked' : ''} ${not att.absent ? 'disabled' : ''} />
                                    </td>
                                    <td style="font-size: 0.8rem; color: var(--text-secondary);">
                                        <c:if test="${att.absent}">
                                            <c:choose>
                                                <c:when test="${att.excused}">
                                                    <span class="badge badge-success">Nghỉ có phép</span> 
                                                    (Không tính tiền suất ăn ngày này)
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge badge-danger">Nghỉ không phép</span>
                                                    (Tính tiền suất ăn)
                                                </c:otherwise>
                                            </c:choose>
                                            <c:if test="${not empty att.reportedAt}">
                                                <br/>Báo lúc: <c:out value="${att.reportedAt}" />
                                            </c:if>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if var="emptyList" test="${empty attendanceList}">
                                <tr>
                                    <td colspan="5" style="text-align: center; color: var(--text-secondary);">
                                        Lớp học hiện tại chưa có học sinh nào.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
                
                <c:if test="${not emptyList}">
                    <div style="margin-top: 1.5rem; text-align: right;">
                        <button type="submit" class="btn btn-primary">Lưu chuyên cần</button>
                    </div>
                </c:if>
            </form>
        </div>
    </div>
</body>
</html>
