<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="activePage" value="dishes" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý món ăn - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
</head>
<body>
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Danh sách món ăn của trường</h1>
                <p>Quản lý các món ăn dinh dưỡng được phục vụ tại trường mầm non</p>
            </div>
        </div>
        
        <c:if test="${param.error == 'SystemError'}">
            <div class="toast-container" style="background-color: #fee2e2; border-color: #fca5a5; color: #b91c1c;">
                Đã xảy ra lỗi hệ thống! Món ăn này có thể đang được dùng trong thực đơn tuần và không thể xoá.
            </div>
        </c:if>
        
        <div class="grid-2-cols">
            <div class="card">
                <div class="card-header">
                    <h2>Danh mục món ăn</h2>
                </div>
                <div class="table-container">
                    <table class="custom-table">
                        <thead>
                            <tr>
                                <th style="width: 80px;">Mã số</th>
                                <th style="width: 220px;">Tên món ăn</th>
                                <th>Mô tả dinh dưỡng / Chế biến</th>
                                <th style="width: 140px; text-align: center;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${dishes}" var="d">
                                <tr>
                                    <td>#<c:out value="${d.dishID}" /></td>
                                    <td><strong><c:out value="${d.dishName}" /></strong></td>
                                    <td><c:out value="${d.description}" /></td>
                                    <td style="text-align: center;">
                                        <div style="display: inline-flex; gap: 0.5rem; justify-content: center; align-items: center;">
                                            <button type="button" class="btn btn-secondary btn-sm" 
                                                    onclick="editDish('${d.dishID}', '${d.dishName}', '${d.description}')">
                                                Sửa
                                            </button>
                                            <button type="button" class="btn btn-danger btn-sm" onclick="confirmDeleteDish('${d.dishID}')">Xóa</button>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty dishes}">
                                <tr>
                                    <td colspan="4" style="text-align: center; color: var(--text-secondary); padding: 2rem;">
                                        Chưa có món ăn nào trong danh mục.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
            
            <div class="card" style="align-self: flex-start;">
                <div class="card-header">
                    <h2 id="formTitle">Thêm món ăn mới</h2>
                </div>
                <form action="dishes" method="POST" id="dishForm">
                    <input type="hidden" name="action" id="formAction" value="add">
                    <input type="hidden" name="dishID" id="dishID" value="">
                    
                    <div class="form-group">
                        <label for="dishName">Tên món ăn *</label>
                        <input type="text" id="dishName" name="dishName" class="form-control" placeholder="Ví dụ: Súp cua bắp ngọt" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="description">Mô tả / Ghi chú</label>
                        <textarea id="description" name="description" class="form-control" rows="4" placeholder="Ví dụ: Giàu canxi, dễ tiêu hoá cho các bé lớp nhà trẻ"></textarea>
                    </div>
                    
                    <div style="display: flex; flex-direction: column; gap: 0.5rem; margin-top: 1.5rem;">
                        <button type="submit" class="btn btn-primary">Lưu món ăn</button>
                        <button type="button" class="btn btn-secondary" id="btnCancel" style="display: none;" onclick="resetForm()">
                            Hủy bỏ sửa
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    
    <script>
        function editDish(id, name, desc) {
            document.getElementById('formTitle').innerText = 'Sửa thông tin món';
            document.getElementById('formAction').value = 'update';
            document.getElementById('dishID').value = id;
            document.getElementById('dishName').value = name;
            document.getElementById('description').value = desc;
            document.getElementById('btnCancel').style.display = 'block';
            document.getElementById('dishName').focus();
        }
        
        function resetForm() {
            document.getElementById('formTitle').innerText = 'Thêm món ăn mới';
            document.getElementById('formAction').value = 'add';
            document.getElementById('dishID').value = '';
            document.getElementById('dishName').value = '';
            document.getElementById('description').value = '';
            document.getElementById('btnCancel').style.display = 'none';
        }
        
        function confirmDeleteDish(dishId) {
            if (confirm('Bạn có chắc chắn muốn xoá món ăn này không?')) {
                window.location.href = 'dishes?action=delete&dishID=' + dishId;
            }
        }
    </script>
</body>
</html>
