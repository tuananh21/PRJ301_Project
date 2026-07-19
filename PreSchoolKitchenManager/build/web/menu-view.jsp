<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="activePage" value="menu" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thực đơn tuần - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
    <style>
        .utility-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background-color: var(--bg-card);
            border: 1px solid var(--border-color);
            padding: 1rem;
            border-radius: var(--radius-sm);
            margin-bottom: 1.5rem;
        }
        .week-navigation {
            display: flex;
            align-items: center;
            gap: 1rem;
            font-weight: 600;
        }
        .dish-list {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }
        .dish-item {
            padding: 0.4rem;
            background-color: #f8fafc;
            border-left: 3px solid var(--primary-color);
            border-radius: 2px;
            font-size: 0.85rem;
        }
        .dish-name-label {
            font-weight: 600;
            color: var(--text-primary);
        }
        .dish-desc-label {
            font-size: 0.75rem;
            color: var(--text-secondary);
            margin-top: 0.15rem;
        }
        .empty-cell {
            color: var(--text-secondary);
            font-style: italic;
            font-size: 0.8rem;
            text-align: center;
            padding: 1rem 0;
        }
        .meal-time-info {
            display: flex;
            flex-direction: column;
        }
        .meal-name {
            font-weight: 600;
            color: var(--text-primary);
        }
        .meal-time {
            font-size: 0.75rem;
            color: var(--text-secondary);
            margin-top: 0.15rem;
        }
    </style>
</head>
<body>
    <jsp:include page="includes/sidebar.jsp" />
    
    <div class="main-wrapper">
        <div class="header-container">
            <div class="page-title">
                <h1>Thực đơn tuần của trẻ</h1>
                <p>Xem thông tin chi tiết thực đơn dinh dưỡng theo tuần và cấp lớp</p>
            </div>
            
            <c:if test="${sessionScope.currentUser.role == 'Manager' or sessionScope.currentUser.role == 'Admin'}">
                <a href="menu-manage?groupId=${selectedGroupId}&week=${selectedWeek}" class="btn btn-primary">
                    Lên thực đơn tuần này
                </a>
            </c:if>
        </div>
        
        <c:if test="${param.msg == 'success'}">
            <div class="toast-container">
                Cập nhật thực đơn tuần thành công!
            </div>
        </c:if>
        
        <div class="utility-bar">
            <form action="menu" method="GET" id="filterForm" style="display: flex; align-items: center; gap: 0.5rem;">
                <input type="hidden" name="week" value="${selectedWeek}">
                <label for="groupId" style="font-size: 0.9rem; font-weight: 600; color: var(--text-secondary);">Cấp học:</label>
                <select name="groupId" id="groupId" class="form-control" style="width: 250px;" onchange="document.getElementById('filterForm').submit();">
                    <c:forEach items="${ageGroups}" var="ag">
                        <option value="${ag.groupID}" ${selectedGroupId == ag.groupID ? 'selected' : ''}>
                            <c:out value="${ag.groupName}" />
                        </option>
                    </c:forEach>
                </select>
            </form>
            
            <div class="week-navigation">
                <a href="menu?groupId=${selectedGroupId}&week=${prevWeek}" class="btn btn-secondary btn-sm" title="Tuần trước">&lt;</a>
                <span class="week-display">
                    Tuần từ: <strong><c:out value="${selectedWeekFormatted}" /></strong>
                </span>
                <a href="menu?groupId=${selectedGroupId}&week=${nextWeek}" class="btn btn-secondary btn-sm" title="Tuần sau">&gt;</a>
            </div>
        </div>
        
        <div class="card">
            <div class="card-header" style="flex-direction: column; align-items: flex-start; gap: 0.25rem;">
                <h2>
                    <c:forEach items="${ageGroups}" var="ag">
                        <c:if test="${selectedGroupId == ag.groupID}">
                            Thực đơn - <c:out value="${ag.groupName}" />
                        </c:if>
                    </c:forEach>
                </h2>
                <p style="font-size: 0.85rem; color: var(--text-secondary);">
                    Mô tả tuần: <c:out value="${weeklyMenu.description != null ? weeklyMenu.description : 'Chưa có mô tả chung'}" />
                </p>
            </div>
            
            <div class="table-container">
                <table class="custom-table">
                    <thead>
                        <tr>
                            <th style="width: 140px; background-color: #f8fafc;">Bữa ăn / Giờ</th>
                            <th>Thứ Hai</th>
                            <th>Thứ Ba</th>
                            <th>Thứ Tư</th>
                            <th>Thứ Năm</th>
                            <th>Thứ Sáu</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${meals}" var="meal">
                            <tr>
                                <td style="background-color: #f8fafc; vertical-align: top;">
                                    <div class="meal-time-info">
                                        <span class="meal-name"><c:out value="${meal.mealName}" /></span>
                                        <span class="meal-time"><c:out value="${meal.mealTime}" /></span>
                                    </div>
                                </td>
                                
                                <c:forEach var="day" begin="2" end="6">
                                    <td style="vertical-align: top; width: 17%;">
                                        <c:set var="cellDishes" value="${menuGrid[day][meal.mealID]}" />
                                        
                                        <c:choose>
                                            <c:when test="${not empty cellDishes}">
                                                <div class="dish-list">
                                                    <c:forEach items="${cellDishes}" var="d">
                                                        <div class="dish-item">
                                                            <div class="dish-name-label">
                                                                <c:out value="${d.dish.dishName}" />
                                                            </div>
                                                            <c:if test="${not empty d.dish.description}">
                                                                <div class="dish-desc-label">
                                                                    <c:out value="${d.dish.description}" />
                                                                </div>
                                                            </c:if>
                                                        </div>
                                                    </c:forEach>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <div class="empty-cell">Chưa lên món</div>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </c:forEach>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>
