public class UTIL_SL_Contacts {
    private static final string CLASS_NAME = 'UTIL_SL_Contacts';
    private static final string METHOD_NAME_AddNewContact = 'AddNewContact';
    private static final string METHOD_NAME_AddNewEventToContact = 'AddNewEventToContact';
    private static final string METHOD_NAME_AddDonationToContact = 'AddDonationToContact';
    public static void AddNewContact(List<Lead> LeadData) {
        Contact newContact = new Contact();
        String sacredNotes = '';
        String CampaignId = '';
        String ContactId ='';
        String EventName ='';
        String SMSConsent = '';
        String CampaignTwilioId = '';
        String isRecurringDonation = '';
        Boolean isAllsubscriber = false;
        Boolean isMonthlyDonor = false;
        for (Lead L: LeadData) {
            SMSConsent = L.SMSConsent__c;
            isRecurringDonation = L.IsRecurringDonation__c;
            //isMonthlyDonor = Boolean.valueOf(L.Contact_Me__c);
            EventName = (String.isnotblank(L.Form_Name__c)?L.Form_Name__c:L.LeadSource);
            List<Contact> listContacts = [Select Id,Email,AccountId,Name,Preferred_Name__c,SMS_Consent__c,Phone, MobilePhone, MailingStreet, MailingCity, MailingState, MailingPostalCode,Unique_Skills__c
                                          From Contact Where Email =: L.Email  OR npe01__HomeEmail__c =: L.Email  OR npe01__WorkEmail__c =: L.Email OR npe01__AlternateEmail__c =: L.Email
                                          OR Alternate_Email2__c =: L.Email OR Alternate_Email3__c =: L.Email OR npe01__Preferred_Email__c =: L.Email];
            //Add New Contact if not exists 
            if (listContacts.isEmpty()) {
                newContact.FirstName = L.FirstName;
                newContact.Preferred_Name__c = L.Preferred_Name__c;
                newContact.LastName = L.LastName;
                newContact.Email = L.Email;
                newContact.Phone = L.Phone;
                newContact.MobilePhone = L.Phone;
                newContact.Birth_Year__c = L.Birth_Year__c;
                newContact.Gender__c = L.Gender__c;
                newContact.Profession__c = L.Occupation__c;
                newContact.Unique_Skills__c = L.Unique_Skills__c;
                newContact.Source__c = L.Program_Heard_Source__c;
                newContact.About_Contact__c = L.About_Yourself__c;
                newContact.LeadSource = EventName;
                newContact.MailingStreet = L.Street;
                newContact.MailingCity = l.City;
                newContact.MailingState = L.State;
                newContact.MailingPostalCode = L.PostalCode;
                newContact.MailingCountry = L.Country;
                newContact.SMS_Consent__c = L.SMSConsent__c;
                newContact.Description = L.Description;
                newContact.Emergency_First_Name__c = L.Emergency_First_Name__c;
                newContact.Emergency_Last_Name__c = L.Emergency_Last_Name__c;
                newContact.Emergency_Relationship__c = L.Emergency_Relationship__c;
                newContact.Emergency_Email__c = L.Emergency_Email__c;
                newContact.Emergency_Phone__c = L.Emergency_Phone__c;
                newContact.Last_Touch_Event__c = L.Form_Name__c;
                newContact.Last_Incoming_Date__c = System.DateTime.now();
                //Local Masjid SLC
                if (L.IsLocalSLC__c == true) {
                    newContact.Local_Masjid__c = 'SLC';
                    newContact.Zone__c = 'Local';
                }
                insert newContact;
                ContactId = newContact.Id;
                
                //Recurring Donationn Data update
                if (isRecurringDonation == 'Recurring') {
            		UpdateRecurringDonation(newContact,L);
                }
                //Create Campaign record for theContact
            	CampaignId = AddNewEventToContact(ContactId, EventName);
                //Add Donation to contact
                if (L.Donation__c > 0) {
                    AddDonationToContact(newContact.Id, newContact.AccountId, L.FirstName + ' ' + L.LastName,L.Donation__c, EventName, CampaignId);
                }
            } else {
                //Update Contact for latest
                UpdateContact(listContacts[0],L);
                ContactId = listContacts[0].Id;
                
                //Recurring Donationn Data update
                if (isRecurringDonation == 'Recurring') {
            		UpdateRecurringDonation(listContacts[0],L);
                }
                //Create Campaign record for theContact
    			CampaignId = AddNewEventToContact(listContacts[0].Id, EventName);
                if (L.Donation__c > 0) {
                    AddDonationToContact(listContacts[0].Id, listContacts[0].AccountId, listContacts[0].Name,L.Donation__c, EventName, CampaignId);
                }
            }
            
            //Common calls for Insert/update
            //Create note for Description
            if (String.isNotBlank(L.Occupation__c)) {
               sacredNotes = sacredNotes + 'Occupation: ' + L.Occupation__c;
            }
            if (String.isNotBlank(L.Occupation_Detail__c)) {
               sacredNotes = sacredNotes + '\r\n Occupation Detail: ' + L.Occupation_Detail__c;
            }
            if (String.isNotBlank(L.Unique_Skills__c)) {
               sacredNotes = sacredNotes + '\r\n Unique Skills: ' + L.Unique_Skills__c;
            }
             if (String.isNotBlank(L.Programs_Attended__c)) {
               sacredNotes = sacredNotes + '\r\n Attended Programs: ' + L.Programs_Attended__c;
            }
            if (String.isNotBlank(L.Program_Heard_Source__c)) {
               sacredNotes = sacredNotes + '\r\n Heard Source: ' + L.Program_Heard_Source__c;
            }
            if (String.isNotBlank(L.About_Yourself__c)) {
               sacredNotes = sacredNotes + '\r\n About yourself: ' + L.About_Yourself__c;
            }
            if (String.isNotBlank(L.Program_Interest__c)) {
               sacredNotes = sacredNotes + '\r\nProgram interest: ' + L.Program_Interest__c;
            }
            //Create note for Description
            if (String.isNotBlank(L.Description)) {
               sacredNotes = sacredNotes + '\r\nComments: ' + L.Description;
            }
            if (String.isNotBlank(sacredNotes)) {
               createNewSacredNote(ContactId,'\r\nNotes',EventName,EventName +'-Notes',sacredNotes);
            }
            //Monthly donor update
            /*if (isMonthlyDonor) {
                newContact.Monthly_Donor_Status__c = 'Interested and Not Contacted';
            }*/
            if (String.isNotBlank(SMSConsent)) {
                if (SMSConsent.containsIgnoreCase('Update me about this program') || SMSConsent.containsIgnoreCase('Update me about all programs')) {
               		CampaignTwilioId = AddNewTwilioEventToContact(ContactId, EventName,L.Phone);
                    isAllsubscriber = true;
            	}
                if (SMSConsent.containsIgnoreCase('All Programs') || SMSConsent == 'Update me about all programs' ) {
                    //Register for All events SMS group
                    AddToAllEventsSMS(ContactId,L.Phone);
                    isAllsubscriber = true;
                }
                if (SMSConsent.containsIgnoreCase('Local Announcements')) {
                    //Register for Local announcements SMS group
                    AddToLocalSMS(ContactId,L.Phone);
                    isAllsubscriber = true;
                }
                if (SMSConsent.containsIgnoreCase('Weekly Dhikr Gathering') || SMSConsent.containsIgnoreCase('Mehfil')) {
                    //Register for Mehfil SMS group
                    AddToMehfilSMS(ContactId,L.Phone);
                    isAllsubscriber = true;
                }
                if (isAllsubscriber == true) {
                    AddToAllSubscriberSMS(ContactId,L.Phone);
                }
            }
        }
    }
    public static void createNewSacredNote(string noteFor, string noteType, string title, string shortnote, string detailnote) {
        SacredNote__c note = new SacredNote__c();
        note.Contact__c = noteFor;
        note.SacredNoteType__c = noteType;
        note.Name = title;
        note.Short_Note__c = shortnote;
        note.Detail_Note__c = detailnote;
        insert note;
    }
    public static void createNewNote(string contactId,string EventName,string noteFor, string NoteDescription) {
        ContentNote cnt = new ContentNote();
        cnt.Content = Blob.valueof(NoteDescription);
        cnt.Title = System.Today().format() + '-' + EventName + '-' + noteFor;
        insert cnt;

        ContentDocumentLink clnk = new ContentDocumentLink();
        clnk.LinkedEntityId = contactId;
        clnk.ContentDocumentId = cnt.Id;
        clnk.ShareType = 'I';
        insert clnk;
    }
    
    public static void UpdateRecurringDonation(Contact existingContact, Lead leadData) {
        existingContact.Auto_Deduction_Invitation_Date__c = System.Today();
        existingContact.auto_Deduction_Amount__c = leadData.Donation__c;
        UPDATE existingContact;
    }
    public static void UpdateContact(Contact existingContact, Lead leadData) {
        string addressNote='';
        boolean isAddressChanged = false;
        //Local Masjid SLC
        if (leadData.IsLocalSLC__c == true) {
            existingContact.Local_Masjid__c = 'SLC';
        	existingContact.Zone__c = 'Local';
        }
         if (String.IsNotBlank(leadData.Preferred_Name__c)) {
        	existingContact.Preferred_Name__c = leadData.Preferred_Name__c;
        }
        if (String.IsNotBlank(leadData.Birth_Year__c)) {
        	existingContact.Birth_Year__c = leadData.Birth_Year__c;
        }
        if (String.IsNotBlank(leadData.Gender__c)) {
        	existingContact.Gender__c = leadData.Gender__c;
        }
        if (String.IsNotBlank(leadData.Occupation__c)) {
        	existingContact.Profession__c = leadData.Occupation__c;
        }
        if (String.IsNotBlank(leadData.SMSConsent__c)) {
        	existingContact.SMS_Consent__c = leadData.SMSConsent__c;
        }
        if (String.IsNotBlank(leadData.Phone)) {
        	existingContact.Phone = leadData.Phone;
            existingContact.MobilePhone = leadData.MobilePhone;
        }
		if (String.IsNotBlank(leadData.Emergency_First_Name__c)) {
        	existingContact.Emergency_First_Name__c = leadData.Emergency_First_Name__c;
        }
        if (String.IsNotBlank(leadData.Emergency_Last_Name__c)) {
        	existingContact.Emergency_Last_Name__c = leadData.Emergency_Last_Name__c;
        }
        if (String.IsNotBlank(leadData.Emergency_Relationship__c)) {
        	existingContact.Emergency_Relationship__c = leadData.Emergency_Relationship__c;
        }
        if (String.IsNotBlank(leadData.Emergency_Phone__c)) {
        	existingContact.Emergency_Phone__c = leadData.Emergency_Phone__c;
        }
        if (String.IsNotBlank(leadData.Emergency_Email__c)) {
        	existingContact.Emergency_Email__c = leadData.Emergency_Email__c;
        }
        //Add Task for address review
        if (String.IsNotBlank(leadData.Street) && leadData.Street <> existingContact.MailingStreet) {
            existingContact.MailingStreet = leadData.Street;
            isAddressChanged = true;
        }
        if (String.IsNotBlank(leadData.City) && leadData.City <> existingContact.MailingCity) {
            existingContact.MailingCity =  leadData.City;
            isAddressChanged = true;
        }
        if (String.IsNotBlank(leadData.State) && leadData.State <> existingContact.MailingState) {
            existingContact.MailingState = leadData.State;
            isAddressChanged = true;
        }
        if (String.IsNotBlank(leadData.PostalCode) && leadData.PostalCode <> existingContact.MailingPostalCode) {
           existingContact.MailingPostalCode = leadData.PostalCode;
           isAddressChanged = true;
        }
        existingContact.Last_Touch_Event__c = leadData.Form_Name__c;
        existingContact.Last_Incoming_Date__c = System.DateTime.now();
        UPDATE existingContact;
        /*if (isAddressChanged == true) {
            Task t  = new Task();
            t.Subject = 'Address Change for ' + existingContact.Name;
            t.whoid = existingContact.id;
            addressNote = 'Address change from ' + existingContact.MailingStreet + ',' + existingContact.MailingCity + ',' + existingContact.MailingState + ',' + existingContact.MailingPostalCode;
            addressNote += ' To ' + leadData.Street + ',' + leadData.City + ',' + leadData.State + ',' + leadData.PostalCode;
            t.Description = addressNote;
            t.IsReminderSet = true;
            insert t;
        }*/
    }
    public static void AddToLocalSMS(String ContactId, String MobilePhone){
    	CampaignMember newEventData = new CampaignMember();
            List<Campaign> varCampaign = [SELECT Id FROM Campaign WHERE Name = 'LOCAL ANNOUNCEMENTS' LIMIT 1];
            if (!varCampaign.IsEmpty()) {
                List<CampaignMember> varCM = [Select Id FROM CampaignMember Where CampaignId =: varCampaign[0].Id  AND MobilePhone =: MobilePhone];
                if (varCM.isEmpty()) {
                    newEventData.ContactId = ContactId;
                    newEventData.CampaignId = varCampaign[0].Id;
                    newEventData.Registration_Date__c = System.Today();
                    newEventData.Status = 'Registered';
                    Insert newEventData;
                }
            }
    }
    public static void AddToMehfilSMS(String ContactId, String MobilePhone){
    	CampaignMember newEventData = new CampaignMember();
            List<Campaign> varCampaign = [SELECT Id FROM Campaign WHERE Name = 'Weekly Dhikr Gathering Registration-Twilio' LIMIT 1];
            if (!varCampaign.IsEmpty()) {
                List<CampaignMember> varCM = [Select Id FROM CampaignMember Where CampaignId =: varCampaign[0].Id  AND MobilePhone =: MobilePhone];
                if (varCM.isEmpty()) {
                    newEventData.ContactId = ContactId;
                    newEventData.CampaignId = varCampaign[0].Id;
                    newEventData.Registration_Date__c = System.Today();
                    newEventData.Status = 'Registered';
                    Insert newEventData;
                }
            }
    }
    public static void AddToAllEventsSMS(String ContactId , String MobilePhone){
    	CampaignMember newEventData = new CampaignMember();
            List<Campaign> varCampaign = [SELECT Id FROM Campaign WHERE Name = 'ALL EVENTS ALERT' LIMIT 1];
            if (!varCampaign.IsEmpty()) {
                List<CampaignMember> varCM = [Select Id FROM CampaignMember Where CampaignId =: varCampaign[0].Id  AND MobilePhone =: MobilePhone];
                if (varCM.isEmpty()) {
                    newEventData.ContactId = ContactId;
                    newEventData.CampaignId = varCampaign[0].Id;
                    newEventData.Registration_Date__c = System.Today();
                    newEventData.Status = 'Registered';
                    Insert newEventData;
                }
            }
    }
    public static void AddToAllSubscriberSMS(String ContactId , String MobilePhone){
    	CampaignMember newEventData = new CampaignMember();
            List<Campaign> varCampaign = [SELECT Id FROM Campaign WHERE Name = 'ALL SUBSCRIBERS' LIMIT 1];
            if (!varCampaign.IsEmpty()) {
                List<CampaignMember> varCM = [Select Id FROM CampaignMember Where CampaignId =: varCampaign[0].Id  AND MobilePhone =: MobilePhone];
                if (varCM.isEmpty()) {
                    newEventData.ContactId = ContactId;
                    newEventData.CampaignId = varCampaign[0].Id;
                    newEventData.Registration_Date__c = System.Today();
                    newEventData.Status = 'Registered';
                    Insert newEventData;
                }
            }
    }
    
    public static String AddNewTwilioEventToContact(String ContactId, String EventName, String MobilePhone){
    	CampaignMember newEventData = new CampaignMember();
        String CampaignId = '';
              List<Campaign> varCampaign = [SELECT Id FROM Campaign WHERE Name =: EventName +'-Twilio' LIMIT 1];
            if (!varCampaign.IsEmpty()) {
                List<CampaignMember> varCM = [Select Id FROM CampaignMember Where CampaignId =: varCampaign[0].Id AND MobilePhone =: MobilePhone ];
                if (varCM.isEmpty()) {
                    newEventData.ContactId = ContactId;
                    newEventData.CampaignId = varCampaign[0].Id;
                    newEventData.Registration_Date__c = System.Today();
                    newEventData.Status = 'Registered';
                    Insert newEventData;
                }
                CampaignId = varCampaign[0].Id;
            }
            return CampaignId;
    }
    public static String AddNewEventToContact(String ContactId, String EventName){
    	CampaignMember newEventData = new CampaignMember();
        String CampaignId = '';
            List<Campaign> varCampaign = [SELECT Id,Name,NumberOfContacts,Max_Allowed_Participants__c,Email_Alert_To__c FROM Campaign WHERE Name =: EventName LIMIT 1];
            if (!varCampaign.IsEmpty()) {
                List<CampaignMember> varCM = [Select Id FROM CampaignMember Where CampaignId =: varCampaign[0].Id  AND ContactId =: ContactId];
                if (varCM.isEmpty()) {
                    newEventData.ContactId = ContactId;
                    newEventData.CampaignId = varCampaign[0].Id;
                    newEventData.Registration_Date__c = System.Today();
                    newEventData.Status = 'Registered';
                    Insert newEventData;
                }
                CampaignId = varCampaign[0].Id;
                //Send Email for MAX attendee
                if (varCampaign[0].Max_Allowed_Participants__c > 0 && varCampaign[0].NumberOfContacts + 1 >= varCampaign[0].Max_Allowed_Participants__c) {
                    List<String> toEmail = New List<String>();
                    List<String> toCc = New List<String>();
                    toEmail.add(varCampaign[0].Email_Alert_To__c);
                    toCc.add('crm@sacredlearning.org');
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(toEmail);
                    email.setCcAddresses(toCc);
                    email.setSubject('SL Salesforce:Program Attendees MAXED out');
                    email.setHtmlBody('SL program ' + varCampaign[0].Name +' has maximum allowed attendees of ' + varCampaign[0].Max_Allowed_Participants__c + ' and registered participants has maxed out. Please disable the registration form.' );
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
                }
            }
            return CampaignId;
    }
    public static void AddDonationToContact(String ContactId,  String AccountId, String ContactName, Decimal DonationAmount, String EventName, String CampaignId){
    	Opportunity newDonationData = new Opportunity();

               newDonationData.Name = (String.IsNotBlank(EventName)?EventName + ' - ':'General - ')  + ContactName;
               newDonationData.ContactId = ContactId;
               newDonationData.AccountId = AccountId;
            	if (CampaignId != '') {
               		newDonationData.CampaignId = CampaignId;
        		}
               newDonationData.LeadSource = EventName;
               newDonationData.Amount = DonationAmount;
               newDonationData.StageName = 'Posted';
               newDonationData.CloseDate = System.Today();
	          Insert newDonationData;

    }
}