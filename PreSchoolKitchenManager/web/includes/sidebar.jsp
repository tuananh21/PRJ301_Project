<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<div class="sidebar">
    <div class="sidebar-logo">
        <div class="sidebar-logo-text">Bếp Ăn Mầm Non</div>
    </div>
    
    <div class="sidebar-user">
        <span class="user-name">
            <c:choose>
                <c:when test="${not empty sessionScope.currentUser}">
                    <c:out value="${sessionScope.currentUser.fullName}" />
                </c:when>
                <c:otherwise>
                    Khách (Guest)
                </c:otherwise>
            </c:choose>
        </span>
        <c:if test="${not empty sessionScope.currentUser}">
            <span class="user-role-badge">
                <c:choose>
                    <c:when test="${sessionScope.currentUser.role == 'Admin'}">Quản trị viên</c:when>
                    <c:when test="${sessionScope.currentUser.role == 'Manager'}">Quản lý bếp</c:when>
                    <c:when test="${sessionScope.currentUser.role == 'Teacher'}">Giáo viên</c:when>
                    <c:when test="${sessionScope.currentUser.role == 'KitchenStaff'}">Nhân viên bếp</c:when>
                    <c:when test="${sessionScope.currentUser.role == 'Parent'}">Phụ huynh</c:when>
                    <c:otherwise><c:out value="${sessionScope.currentUser.role}" /></c:otherwise>
                </c:choose>
            </span>
        </c:if>
    </div>
    
    <ul class="sidebar-menu">
        <li class="sidebar-item ${activePage == 'menu' ? 'active' : ''}">
            <a href="menu">
                Xem thực đơn tuần
            </a>
        </li>
        
        <c:if test="${sessionScope.currentUser.role == 'Manager' or sessionScope.currentUser.role == 'Admin'}">
            <li class="sidebar-item ${activePage == 'menu-manage' ? 'active' : ''}">
                <a href="menu-manage">
                    Lên thực đơn tuần
                </a>
            </li>
            <li class="sidebar-item ${activePage == 'dishes' ? 'active' : ''}">
                <a href="dishes">
                    Quản lý món ăn
                </a>
            </li>
            <li class="sidebar-item ${activePage == 'ingredients' ? 'active' : ''}">
                <a href="ingredients?action=list">
                    Quản lý kho nguyên liệu
                </a>
            </li>
            <li class="sidebar-item ${activePage == 'recipes' ? 'active' : ''}">
                <a href="ingredients?action=recipe">
                    Công thức món ăn
                </a>
            </li>
        </c:if>
        
        <c:if test="${sessionScope.currentUser.role == 'Teacher'}">
            <li class="sidebar-item ${activePage == 'attendance' ? 'active' : ''}">
                <a href="attendance?action=view">
                    Điểm danh & Báo nghỉ
                </a>
            </li>
        </c:if>
        
        <c:if test="${sessionScope.currentUser.role == 'Parent'}">
            <li class="sidebar-item ${activePage == 'attendance' ? 'active' : ''}">
                <a href="attendance?action=view">
                    Báo nghỉ & Chuyên cần
                </a>
            </li>
        </c:if>
        
        <c:if test="${sessionScope.currentUser.role == 'KitchenStaff'}">
            <li class="sidebar-item ${activePage == 'attendance' ? 'active' : ''}">
                <a href="attendance?action=view">
                    Xem lượng Suất ăn ngày
                </a>
            </li>
            <li class="sidebar-item ${activePage == 'consumption' ? 'active' : ''}">
                <a href="ingredients?action=list">
                    Tiêu thụ nguyên liệu ngày
                </a>
            </li>
        </c:if>
        
        <c:if test="${sessionScope.currentUser.role == 'Admin'}">
            <li class="sidebar-item ${activePage == 'users' ? 'active' : ''}">
                <a href="users?action=list">
                    Quản lý người dùng
                </a>
            </li>
        </c:if>
        
        <c:choose>
            <c:when test="${not empty sessionScope.currentUser}">
                <li class="sidebar-item logout">
                    <a href="auth?action=logout">
                        Đăng xuất
                    </a>
                </li>
            </c:when>
            <c:otherwise>
                <li class="sidebar-item logout" style="border-top: none;">
                    <a href="login.jsp" style="color: #38bdf8;">
                        Đăng nhập
                    </a>
                </li>
            </c:otherwise>
        </c:choose>
    </ul>
</div>
