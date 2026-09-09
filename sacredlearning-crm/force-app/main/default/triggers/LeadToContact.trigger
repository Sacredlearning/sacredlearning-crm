trigger LeadToContact on Lead (after insert) {
    UTIL_SL_Contacts.AddNewContact(Trigger.New);
}