<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
</head>
<body class="login-body">
    <div class="login-card">
        <div class="login-header">
            <h1>Hệ thống Bếp ăn Mầm non</h1>
            <p>Vui lòng đăng nhập tài khoản của bạn</p>
        </div>
        
        <c:if test="${param.error == 'invalid'}">
            <div style="background-color: #fee2e2; border: 1px solid #fca5a5; color: #b91c1c; padding: 0.5rem 0.75rem; border-radius: var(--radius-sm); margin-bottom: 1rem; font-size: 0.85rem;">
                Tài khoản hoặc mật khẩu không chính xác.
            </div>
        </c:if>
        <c:if test="${param.error == 'AccessDenied'}">
            <div style="background-color: #fef3c7; border: 1px solid #fde68a; color: #b45309; padding: 0.5rem 0.75rem; border-radius: var(--radius-sm); margin-bottom: 1rem; font-size: 0.85rem;">
                Bạn không có quyền truy cập tính năng này.
            </div>
        </c:if>

        <form action="auth" method="POST">
            <input type="hidden" name="action" value="login">
            
            <div class="form-group">
                <label for="username">Tên đăng nhập</label>
                <input type="text" id="username" name="username" class="form-control" placeholder="Ví dụ: manager" required>
            </div>
            
            <div class="form-group">
                <label for="password">Mật khẩu</label>
                <input type="password" id="password" name="password" class="form-control" placeholder="••••••••" required>
            </div>
            
            <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 1rem; padding: 0.75rem;">Đăng nhập</button>
        </form>
        
        <div class="demo-accounts">
            <p>Tài khoản dùng thử (Demo):</p>
            <ul class="demo-list">
                <li>Quản lý bếp: <span>manager</span> / <span>manager123</span></li>
                <li>Quản trị viên (Admin): <span>admin</span> / <span>admin123</span></li>
                <li>Giáo viên: <span>teacher</span> / <span>teacher123</span></li>
                <li>Nhân viên bếp: <span>kitchen</span> / <span>kitchen123</span></li>
                <li>Phụ huynh: <span>parent</span> / <span>parent123</span></li>
            </ul>
        </div>
    </div>
</body>
</html>
