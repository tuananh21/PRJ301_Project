<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Người dùng - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
    <script>
        function fillEditForm(userID, username, fullName, role) {
            document.getElementById("editUserID").value = userID;
            document.getElementById("editUsername").value = username;
            document.getElementById("editFullName").value = fullName;
            document.getElementById("editRole").value = role;
            document.getElementById("editPassword").value = ""; // clear password
            
            document.getElementById("editCard").style.display = "block";
            document.getElementById("editCard").scrollIntoView({ behavior: 'smooth' });
        }
        function cancelEdit() {
            document.getElementById("editCard").style.display = "none";
        }
        function confirmDeleteUser(userId) {
            if (confirm('Bạn có chắc chắn muốn xóa người dùng này?')) {
                window.location.href = 'users?action=delete&userID=' + userId;
            }
        }
    </script>
</head>
<body>
    <c:set var="activePage" value="users" scope="request" />
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Quản lý Hệ thống Người dùng</h1>
                <p>Khai báo tài khoản, thay đổi thông tin và gán phân quyền hoạt động trong trường</p>
            </div>
        </div>

        <c:if test="${not empty sessionScope.toastMsg}">
            <div class="toast-container">
                <c:out value="${sessionScope.toastMsg}" />
                <% session.removeAttribute("toastMsg"); %>
            </div>
        </c:if>

        <div class="grid-2-cols">
            <!-- Left Column: User Account Table List -->
            <div class="card">
                <div class="card-header">
                    <h2>Danh sách tài khoản trong trường</h2>
                </div>
                <div class="table-container">
                    <table class="custom-table">
                        <thead>
                            <tr>
                                <th style="width: 60px;">Mã</th>
                                <th>Tên đăng nhập</th>
                                <th>Họ và tên</th>
                                <th>Vai trò quyền</th>
                                <th style="width: 140px; text-align: center;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${users}">
                                <tr>
                                    <td><c:out value="${u.userID}" /></td>
                                    <td><strong><c:out value="${u.username}" /></strong></td>
                                    <td><c:out value="${u.fullName}" /></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.role == 'Admin'}">
                                                <span class="badge badge-danger">Quản trị hệ thống</span>
                                            </c:when>
                                            <c:when test="${u.role == 'Manager'}">
                                                <span class="badge badge-warning">Quản lý bếp</span>
                                            </c:when>
                                            <c:when test="${u.role == 'Teacher'}">
                                                <span class="badge badge-info">Giáo viên lớp</span>
                                            </c:when>
                                            <c:when test="${u.role == 'KitchenStaff'}">
                                                <span class="badge badge-success">Nhân viên bếp</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-secondary">Phụ huynh học sinh</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td style="text-align: center;">
                                        <div style="display: inline-flex; gap: 0.5rem; justify-content: center; align-items: center;">
                                            <button type="button" class="btn btn-secondary btn-sm" 
                                                    onclick="fillEditForm(${u.userID}, '${u.username}', '${u.fullName}', '${u.role}')">
                                                Sửa
                                            </button>
                                            <c:if test="${u.userID != sessionScope.currentUser.userID}">
                                                <button type="button" class="btn btn-danger btn-sm" onclick="confirmDeleteUser(${u.userID})">Xóa</button>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty users}">
                                <tr>
                                    <td colspan="5" style="text-align: center; color: var(--text-secondary);">
                                        Hệ thống chưa có tài khoản nào.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Right Column: Add / Edit Account Cards -->
            <div style="display: flex; flex-direction: column; gap: 1.5rem;">
                <!-- Card 1: Add User -->
                <div class="card">
                    <div class="card-header">
                        <h2>Tạo tài khoản mới</h2>
                    </div>
                    <form action="users?action=add" method="post">
                        <div class="form-group">
                            <label for="addUsername">Tên đăng nhập (username)</label>
                            <input type="text" id="addUsername" name="username" class="form-control" required placeholder="Ví dụ: parent2" />
                        </div>
                        <div class="form-group">
                            <label for="addPassword">Mật khẩu</label>
                            <input type="password" id="addPassword" name="password" class="form-control" required placeholder="Ví dụ: 123" />
                        </div>
                        <div class="form-group">
                            <label for="addFullName">Họ và tên hiển thị</label>
                            <input type="text" id="addFullName" name="fullName" class="form-control" required placeholder="Ví dụ: Trần Văn Nam" />
                        </div>
                        <div class="form-group">
                            <label for="addRole">Vai trò phân quyền</label>
                            <select id="addRole" name="role" class="form-control" required>
                                <option value="Parent">Parent (Phụ huynh)</option>
                                <option value="Teacher">Teacher (Giáo viên)</option>
                                <option value="KitchenStaff">KitchenStaff (Nhân viên Bếp)</option>
                                <option value="Manager">Manager (Quản lý Bếp)</option>
                                <option value="Admin">Admin (Quản trị hệ thống)</option>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-primary" style="width: 100%;">Tạo tài khoản</button>
                    </form>
                </div>

                <!-- Card 2: Edit User (Hidden by default, shown dynamically via JS) -->
                <div id="editCard" class="card" style="display: none; border-color: var(--primary-color);">
                    <div class="card-header">
                        <h2 style="color: var(--primary-color);">Cập nhật tài khoản</h2>
                    </div>
                    <form action="users?action=update" method="post">
                        <input type="hidden" id="editUserID" name="userID" />
                        
                        <div class="form-group">
                            <label>Tên đăng nhập (Không thể sửa)</label>
                            <input type="text" id="editUsername" class="form-control" disabled style="background-color: #f1f5f9;" />
                        </div>
                        <div class="form-group">
                            <label for="editPassword">Mật khẩu mới (Bắt buộc điền lại)</label>
                            <input type="password" id="editPassword" name="password" class="form-control" required placeholder="Nhập mật khẩu mới hoặc cũ" />
                        </div>
                        <div class="form-group">
                            <label for="editFullName">Họ và tên hiển thị</label>
                            <input type="text" id="editFullName" name="fullName" class="form-control" required />
                        </div>
                        <div class="form-group">
                            <label for="editRole">Vai trò phân quyền</label>
                            <select id="editRole" name="role" class="form-control" required>
                                <option value="Parent">Parent (Phụ huynh)</option>
                                <option value="Teacher">Teacher (Giáo viên)</option>
                                <option value="KitchenStaff">KitchenStaff (Nhân viên Bếp)</option>
                                <option value="Manager">Manager (Quản lý Bếp)</option>
                                <option value="Admin">Admin (Quản trị hệ thống)</option>
                            </select>
                        </div>
                        
                        <div style="display: flex; gap: 0.5rem; margin-top: 1.25rem;">
                            <button type="submit" class="btn btn-primary" style="flex: 1;">Cập nhật</button>
                            <button type="button" class="btn btn-secondary" onclick="cancelEdit()" style="flex: 1;">Hủy bỏ</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
