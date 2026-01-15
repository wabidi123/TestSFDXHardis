# Celine OMS Subflow  update Order Summary Cancellation Reasons

## Flow Diagram

```mermaid
%% If you read this, your Markdown visualizer does not handle MermaidJS syntax.
%% - If you are in VS Code, install extension `Markdown Preview Mermaid Support` at https://marketplace.visualstudio.com/items?itemName=bierner.markdown-mermaid
%% - If you are using sfdx-hardis, try to define env variable `MERMAID_MODES=cli,docker` ,then run again the command to regenerate markdown with SVG images.
%% - If you are within mkdocs-material, define mermaid plugin in `mkdocs.yml` as described in https://squidfunk.github.io/mkdocs-material/extensions/mermaid/
%% - As a last resort, you can copy-paste this MermaidJS code into https://mermaid.live/ to see the flow diagram

flowchart TB
START(["START<br/><b>AutoLaunched Flow</b></br>"]):::startClass
click START "#general-information" "2177504071"

set_AllCancelationReasonAreSame_to_false[\"🟰 <em></em><br/>set AllCancelationReasonAreSame to false"/]:::assignments
click set_AllCancelationReasonAreSame_to_false "#set_allcancelationreasonaresame_to_false" "3415269406"

Are_All_Cancelation_Reason_Same{"🔀 <em></em><br/>Are All Cancelation Reason Same ?"}:::decisions
click Are_All_Cancelation_Reason_Same "#are_all_cancelation_reason_same" "1775487163"

Cancelation_reason{"🔀 <em></em><br/>Cancelation reason ?"}:::decisions
click Cancelation_reason "#cancelation_reason" "1707800301"

Is_Canceled_reason_not_same{"🔀 <em></em><br/>Is Canceled reason not same"}:::decisions
click Is_Canceled_reason_not_same "#is_canceled_reason_not_same" "146398246"

Status_is_rejected{"🔀 <em></em><br/>Status is rejected ?"}:::decisions
click Status_is_rejected "#status_is_rejected" "1983217666"

loop_through_all_FO{{"🔁 <em></em><br/>loop through all FO"}}:::loops
click loop_through_all_FO "#loop_through_all_fo" "473093667"

get_all_related_FO[("🔍 <em></em><br/>get All related FO")]:::recordLookups
click get_all_related_FO "#get_all_related_fo" "3779640841"

update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation[("🛠️ <em></em><br/>update OS Y2 cancellation reason to several reasons of cancellation")]:::recordUpdates
click update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation "#update_os_y2_cancellation_reason_to_several_reasons_of_cancellation" "2835603214"

update_OS_Y2_cancellation_reasons[("🛠️ <em></em><br/>update OS Y2 cancellation reasons")]:::recordUpdates
click update_OS_Y2_cancellation_reasons "#update_os_y2_cancellation_reasons" "3880861147"

update_OS_Y2_cancellation_reasons_FRC[("🛠️ <em></em><br/>update OS Y2 cancellation reasons")]:::recordUpdates
click update_OS_Y2_cancellation_reasons_FRC "#update_os_y2_cancellation_reasons_frc" "3260357654"

update_OS_Y2_cancellation_reasons_RCL[("🛠️ <em></em><br/>update OS Y2 cancellation reasons")]:::recordUpdates
click update_OS_Y2_cancellation_reasons_RCL "#update_os_y2_cancellation_reasons_rcl" "672839714"

set_AllCancelationReasonAreSame_to_false --> loop_through_all_FO
Are_All_Cancelation_Reason_Same --> |"All Cancelation Reason Are Same"| Cancelation_reason
Are_All_Cancelation_Reason_Same --> |"Default Outcome"| update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation
Cancelation_reason --> |"ETI"| update_OS_Y2_cancellation_reasons
Cancelation_reason --> |"RCL"| update_OS_Y2_cancellation_reasons_RCL
Cancelation_reason --> |"FRC"| update_OS_Y2_cancellation_reasons_FRC
Cancelation_reason --> |"Default Outcome"| END_Cancelation_reason
Is_Canceled_reason_not_same --> |"canceled reason is not FRC"| set_AllCancelationReasonAreSame_to_false
Is_Canceled_reason_not_same --> |"Default Outcome"| loop_through_all_FO
Status_is_rejected --> |"Status is Rejected"| loop_through_all_FO
Status_is_rejected --> |"Status is not Rejected"| Is_Canceled_reason_not_same
loop_through_all_FO --> |"For Each"|Status_is_rejected
loop_through_all_FO ---> |"After Last"|Are_All_Cancelation_Reason_Same
get_all_related_FO --> loop_through_all_FO
update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation --> END_update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation
update_OS_Y2_cancellation_reasons --> END_update_OS_Y2_cancellation_reasons
update_OS_Y2_cancellation_reasons_FRC --> END_update_OS_Y2_cancellation_reasons_FRC
update_OS_Y2_cancellation_reasons_RCL --> END_update_OS_Y2_cancellation_reasons_RCL
START -->  get_all_related_FO
END_Cancelation_reason(( END )):::endClass
END_update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation(( END )):::endClass
END_update_OS_Y2_cancellation_reasons(( END )):::endClass
END_update_OS_Y2_cancellation_reasons_FRC(( END )):::endClass
END_update_OS_Y2_cancellation_reasons_RCL(( END )):::endClass


classDef actionCalls fill:#D4E4FC,color:black,text-decoration:none,max-height:100px
classDef assignments fill:#FBEED7,color:black,text-decoration:none,max-height:100px
classDef collectionProcessors fill:#F0E3FA,color:black,text-decoration:none,max-height:100px
classDef customErrors fill:#FFE9E9,color:black,text-decoration:none,max-height:100px
classDef decisions fill:#FDEAF6,color:black,text-decoration:none,max-height:100px
classDef loops fill:#FDEAF6,color:black,text-decoration:none,max-height:100px
classDef recordCreates fill:#FFF8C9,color:black,text-decoration:none,max-height:100px
classDef recordDeletes fill:#FFF8C9,color:black,text-decoration:none,max-height:100px
classDef recordLookups fill:#EDEAFF,color:black,text-decoration:none,max-height:100px
classDef recordUpdates fill:#FFF8C9,color:black,text-decoration:none,max-height:100px
classDef screens fill:#DFF6FF,color:black,text-decoration:none,max-height:100px
classDef subflows fill:#D4E4FC,color:black,text-decoration:none,max-height:100px
classDef startClass fill:#D9F2E6,color:black,text-decoration:none,max-height:100px
classDef endClass fill:#F9BABA,color:black,text-decoration:none,max-height:100px
classDef transforms fill:#FDEAF6,color:black,text-decoration:none,max-height:100px


```

<!-- Flow description -->

## General Information

|<!-- -->|<!-- -->|
|:---|:---|
|Process Type| Auto Launched Flow|
|Label|Celine OMS Subflow  update Order Summary Cancellation Reasons|
|Status|Active|
|Description|Check if all cancelled FO related to the current Order are in "Y2 blocking reason" equal to "ETI" and update Cancelled reason on the OS to "IT issue"|
|Environments|Default|
|Interview Label|Celine OMS Subflow {!$Flow.CurrentDateTime}|
| Builder Type (PM)|LightningFlowBuilder|
| Canvas Mode (PM)|AUTO_LAYOUT_CANVAS|
| Origin Builder Type (PM)|LightningFlowBuilder|
|Connector|[get_all_related_FO](#get_all_related_fo)|
|Next Node|[get_all_related_FO](#get_all_related_fo)|


## Variables

|Name|Data Type|Is Collection|Is Input|Is Output|Object Type|Description|
|:-- |:--:|:--:|:--:|:--:|:--:|:--  |
|AllCancelationReasonsAreSame|Boolean|⬜|✅|⬜|<!-- -->|<!-- -->|
|BlockingReason|String|⬜|✅|⬜|<!-- -->|<!-- -->|
|FulfillmentOrder|SObject|⬜|✅|✅|FulfillmentOrder|<!-- -->|


## Flow Nodes Details

### set_AllCancelationReasonAreSame_to_false

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Assignment|
|Label|set AllCancelationReasonAreSame to false|
|Connector|[loop_through_all_FO](#loop_through_all_fo)|


#### Assignments

|Assign To Reference|Operator|Value|
|:-- |:--:|:--: |
|AllCancelationReasonsAreSame| Assign|⬜|




### Are_All_Cancelation_Reason_Same

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Decision|
|Label|Are All Cancelation Reason Same ?|
|Default Connector|[update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation](#update_os_y2_cancellation_reason_to_several_reasons_of_cancellation)|
|Default Connector Label|Default Outcome|


#### Rule All_Cancelation_Reason_Are_Same (All Cancelation Reason Are Same)

|<!-- -->|<!-- -->|
|:---|:---|
|Connector|[Cancelation_reason](#cancelation_reason)|
|Condition Logic|and|




|Condition Id|Left Value Reference|Operator|Right Value|
|:-- |:-- |:--:|:--: |
|1|AllCancelationReasonsAreSame| Equal To|✅|




### Cancelation_reason

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Decision|
|Label|Cancelation reason ?|
|Default Connector Label|Default Outcome|


#### Rule ETI (ETI)

|<!-- -->|<!-- -->|
|:---|:---|
|Connector|[update_OS_Y2_cancellation_reasons](#update_os_y2_cancellation_reasons)|
|Condition Logic|and|




|Condition Id|Left Value Reference|Operator|Right Value|
|:-- |:-- |:--:|:--: |
|1|BlockingReason| Equal To|ETI|




#### Rule RCL (RCL)

|<!-- -->|<!-- -->|
|:---|:---|
|Connector|[update_OS_Y2_cancellation_reasons_RCL](#update_os_y2_cancellation_reasons_rcl)|
|Condition Logic|and|




|Condition Id|Left Value Reference|Operator|Right Value|
|:-- |:-- |:--:|:--: |
|1|BlockingReason| Equal To|RCL|




#### Rule FRC (FRC)

|<!-- -->|<!-- -->|
|:---|:---|
|Connector|[update_OS_Y2_cancellation_reasons_FRC](#update_os_y2_cancellation_reasons_frc)|
|Condition Logic|and|




|Condition Id|Left Value Reference|Operator|Right Value|
|:-- |:-- |:--:|:--: |
|1|BlockingReason| Equal To|FRC|




### Is_Canceled_reason_not_same

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Decision|
|Label|Is Canceled reason not same|
|Description|check if the the canceled reason is ECO Technical issue	(ETI)|
|Default Connector|[loop_through_all_FO](#loop_through_all_fo)|
|Default Connector Label|Default Outcome|


#### Rule canceled_reason_is_not_same (canceled reason is not FRC)

|<!-- -->|<!-- -->|
|:---|:---|
|Connector|[set_AllCancelationReasonAreSame_to_false](#set_allcancelationreasonaresame_to_false)|
|Condition Logic|or|




|Condition Id|Left Value Reference|Operator|Right Value|
|:-- |:-- |:--:|:--: |
|1|loop_through_all_FO.cel_reason_code__c| Not Equal To|BlockingReason|
|2|loop_through_all_FO.Status| Not Equal To|Canceled|




### Status_is_rejected

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Decision|
|Label|Status is rejected ?|
|Description|Check if the FO is Rejected|
|Default Connector|[Is_Canceled_reason_not_same](#is_canceled_reason_not_same)|
|Default Connector Label|Status is not Rejected|


#### Rule Status_Rejected (Status is Rejected)

|<!-- -->|<!-- -->|
|:---|:---|
|Connector|[loop_through_all_FO](#loop_through_all_fo)|
|Condition Logic|and|




|Condition Id|Left Value Reference|Operator|Right Value|
|:-- |:-- |:--:|:--: |
|1|loop_through_all_FO.Status| Equal To|Rejected|




### loop_through_all_FO

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Loop|
|Label|loop through all FO|
|Collection Reference|[get_all_related_FO](#get_all_related_fo)|
|Iteration Order|Asc|
|Next Value Connector|[Status_is_rejected](#status_is_rejected)|
|No More Values Connector|[Are_All_Cancelation_Reason_Same](#are_all_cancelation_reason_same)|


### get_all_related_FO

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Record Lookup|
|Object|FulfillmentOrder|
|Label|get All related FO|
|Description|get all FO related to this order|
|Assign Null Values If No Records Found|⬜|
|Get First Record Only|⬜|
|Store Output Automatically|✅|
|Connector|[loop_through_all_FO](#loop_through_all_fo)|


#### Filters (logic: **and**)

|Filter Id|Field|Operator|Value|
|:-- |:-- |:--:|:--: |
|1|OrderSummaryId| Equal To|FulfillmentOrder.OrderSummaryId|




### update_OS_Y2_cancellation_reason_to_several_reasons_of_cancellation

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Record Update|
|Object|OrderSummary|
|Label|update OS Y2 cancellation reason to several reasons of cancellation|


#### Filters (logic: **and**)

|Filter Id|Field|Operator|Value|
|:-- |:-- |:--:|:--: |
|1|Id| Equal To|FulfillmentOrder.OrderSummaryId|
|2|Status| Equal To|Canceled|




#### Input Assignments

|Field|Value|
|:-- |:--: |
|cel_cancel_reason__c|Several reasons of cancellation|




### update_OS_Y2_cancellation_reasons

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Record Update|
|Object|OrderSummary|
|Label|update OS Y2 cancellation reasons|


#### Filters (logic: **and**)

|Filter Id|Field|Operator|Value|
|:-- |:-- |:--:|:--: |
|1|Id| Equal To|FulfillmentOrder.OrderSummaryId|




#### Input Assignments

|Field|Value|
|:-- |:--: |
|cel_cancel_reason__c|IT issue|




### update_OS_Y2_cancellation_reasons_FRC

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Record Update|
|Object|OrderSummary|
|Label|update OS Y2 cancellation reasons|


#### Filters (logic: **and**)

|Filter Id|Field|Operator|Value|
|:-- |:-- |:--:|:--: |
|1|Id| Equal To|FulfillmentOrder.OrderSummaryId|




#### Input Assignments

|Field|Value|
|:-- |:--: |
|cel_cancel_reason__c|Fraud check issue at preparation|




### update_OS_Y2_cancellation_reasons_RCL

|<!-- -->|<!-- -->|
|:---|:---|
|Type|Record Update|
|Object|OrderSummary|
|Label|update OS Y2 cancellation reasons|


#### Filters (logic: **and**)

|Filter Id|Field|Operator|Value|
|:-- |:-- |:--:|:--: |
|1|Id| Equal To|FulfillmentOrder.OrderSummaryId|




#### Input Assignments

|Field|Value|
|:-- |:--: |
|cel_cancel_reason__c|Product Recall|








___

_Documentation generated from branch null by [sfdx-hardis](https://sfdx-hardis.cloudity.com), featuring [salesforce-flow-visualiser](https://github.com/toddhalfpenny/salesforce-flow-visualiser)_