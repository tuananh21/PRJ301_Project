package model;

import java.sql.Date;

public class WeeklyMenu {
    private int menuID;
    private Date weekStartDate;
    private int groupID;
    private String description;
    private AgeGroup ageGroup; // Joined field for easy template rendering

    public WeeklyMenu() {}

    public WeeklyMenu(int menuID, Date weekStartDate, int groupID, String description) {
        this.menuID = menuID;
        this.weekStartDate = weekStartDate;
        this.groupID = groupID;
        this.description = description;
    }

    public int getMenuID() {
        return menuID;
    }

    public void setMenuID(int menuID) {
        this.menuID = menuID;
    }

    public Date getWeekStartDate() {
        return weekStartDate;
    }

    public void setWeekStartDate(Date weekStartDate) {
        this.weekStartDate = weekStartDate;
    }

    public int getGroupID() {
        return groupID;
    }

    public void setGroupID(int groupID) {
        this.groupID = groupID;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public AgeGroup getAgeGroup() {
        return ageGroup;
    }

    public void setAgeGroup(AgeGroup ageGroup) {
        this.ageGroup = ageGroup;
    }
}
