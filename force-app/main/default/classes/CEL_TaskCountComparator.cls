public class CEL_TaskCountComparator implements Comparator<Id> {
    Map<Id, Integer> taskCountMap;

    public CEL_TaskCountComparator(Map<Id, Integer> taskCountMap) {
        this.taskCountMap = taskCountMap;
    }

    public Integer compare(Id userId1, Id userId2) {
        Integer count1 = taskCountMap.get(userId1) != null ? taskCountMap.get(userId1) : 0;
        Integer count2 = taskCountMap.get(userId2) != null ? taskCountMap.get(userId2) : 0;
        if (count1 == count2){
            return 0;
        }
        return count1 < count2 ? -1 : 1;
    }
}