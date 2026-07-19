<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="activePage" value="menu-manage" scope="request" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lên thực đơn tuần - Bếp Ăn Mầm Non</title>
    <link rel="stylesheet" href="css/styles.css?v=1.0.2">
    <link rel="stylesheet" href="css/datepicker.css">
    <script src="js/datepicker.js"></script>
    <style>
        .form-header-card {
            background-color: var(--bg-card);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-sm);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
        }
        .form-row {
            display: flex;
            gap: 1.5rem;
            flex-wrap: wrap;
        }
        .form-row .form-group {
            flex: 1;
            min-width: 250px;
        }
        .dish-selector-container {
            max-height: 200px;
            overflow-y: auto;
            border: 1px solid var(--border-light);
            border-radius: var(--radius-sm);
            padding: 0.5rem;
            display: flex;
            flex-direction: column;
            gap: 0.35rem;
            background: #f8fafc;
        }
        .dish-checkbox-item {
            display: flex;
            align-items: flex-start;
            gap: 0.5rem;
            font-size: 0.8rem;
            padding: 0.25rem 0.4rem;
            border-radius: 2px;
            cursor: pointer;
            transition: var(--transition-fast);
        }
        .dish-checkbox-item:hover {
            background-color: #cbd5e1;
        }
        .dish-checkbox-info {
            display: flex;
            flex-direction: column;
        }
        .dish-checkbox-name {
            font-weight: 600;
            color: var(--text-primary);
        }
        .dish-checkbox-desc {
            font-size: 0.7rem;
            color: var(--text-secondary);
        }
        .form-actions {
            margin-top: 1.5rem;
            display: flex;
            justify-content: flex-end;
            gap: 1rem;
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
                <h1>Lên / Sửa thực đơn tuần</h1>
                <p>Thiết lập món ăn chi tiết cho từng bữa ăn của trẻ trong tuần</p>
            </div>
            
            <a href="menu?groupId=${selectedGroupId}&week=${selectedWeek}" class="btn btn-secondary">
                Quay lại xem
            </a>
        </div>
        
        <c:if test="${param.msg == 'error'}">
            <div class="toast-container" style="background-color: #fee2e2; border-color: #fca5a5; color: #b91c1c;">
                Có lỗi xảy ra trong quá trình lưu thực đơn. Vui lòng kiểm tra lại.
            </div>
        </c:if>
        
        <form action="menu-manage" method="POST">
            <div class="form-header-card">
                <div class="form-row">
                    <div class="form-group">
                        <label for="groupId">Cấp học áp dụng</label>
                        <select name="groupId" id="groupId" class="form-control" onchange="window.location.href='menu-manage?groupId=' + this.value + '&week=${selectedWeek}'">
                            <c:forEach items="${ageGroups}" var="ag">
                                <option value="${ag.groupID}" ${selectedGroupId == ag.groupID ? 'selected' : ''}>
                                    <c:out value="${ag.groupName}" />
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label for="weekStartDate">Tuần áp dụng (Ngày bắt đầu - Thứ 2)</label>
                        <input type="text" id="weekStartDate" name="weekStartDate" class="form-control datepicker-input" placeholder="ngày/tháng/năm" value="${selectedWeekFormatted}" onchange="window.location.href='menu-manage?groupId=${selectedGroupId}&week=' + this.value" required>
                    </div>
                </div>
                
                <div class="form-group" style="margin-top: 1rem;">
                    <label for="description">Mô tả chung / Tiêu đề thực đơn</label>
                    <input type="text" id="description" name="description" class="form-control" 
                           value="${weeklyMenu != null ? weeklyMenu.description : 'Thực đơn tuần mới'}" 
                           placeholder="Ví dụ: Thực đơn lớp mẫu giáo tuần 4 tháng 7" required>
                </div>
            </div>
            
            <div class="card">
                <div class="card-header" style="flex-direction: column; align-items: flex-start; gap: 0.25rem;">
                    <h2>Bảng chọn món ăn trong tuần</h2>
                    <p style="font-size: 0.8rem; color: var(--text-secondary);">
                        Tích chọn một hoặc nhiều món ăn phù hợp cho từng bữa ăn. Cần thêm món ăn mới? Hãy truy cập trang <a href="dishes" target="_blank" style="color: var(--primary-color); font-weight: 600; text-decoration: underline;">Quản lý món ăn</a>.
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
                                        <td style="vertical-align: top; width: 17%; min-width: 180px;">
                                            <div class="dish-selector-container">
                                                <c:forEach items="${allDishes}" var="dish">
                                                    <c:set var="selectKey" value="${day}_${meal.mealID}_${dish.dishID}" />
                                                    
                                                    <label class="dish-checkbox-item" for="chk_${selectKey}">
                                                        <input type="checkbox" name="dishes_${day}_${meal.mealID}" value="${dish.dishID}" 
                                                               id="chk_${selectKey}" 
                                                               ${currentSelections[selectKey] ? 'checked' : ''}>
                                                        <div class="dish-checkbox-info">
                                                            <span class="dish-checkbox-name"><c:out value="${dish.dishName}" /></span>
                                                            <c:if test="${not empty dish.description}">
                                                                <span class="dish-checkbox-desc"><c:out value="${dish.description}" /></span>
                                                            </c:if>
                                                        </div>
                                                    </label>
                                                </c:forEach>
                                            </div>
                                        </td>
                                    </c:forEach>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
                
                <div class="form-actions">
                    <a href="menu?groupId=${selectedGroupId}&week=${selectedWeek}" class="btn btn-secondary">Hủy bỏ</a>
                    <button type="submit" class="btn btn-primary">Lưu thực đơn</button>
                </div>
            </div>
        </form>
    </div>
</body>
</html>
