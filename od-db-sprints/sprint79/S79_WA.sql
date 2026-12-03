create or replace TRIGGER OD_TR_DS_HDR_RSLT_CDE  BEFORE INSERT  on  NCI_DS_RSLT for each row
BEGIN
    :new.ITEM_ID_2 := :new.ITEM_ID;
    :new.VER_NR_2 := :new.VER_NR;
END ;
/


--- S79_WA_2.
    create or replace TRIGGER TR_NCI_MDL_INS
AFTER INSERT
   ON NCI_MDL
   FOR EACH ROW
DECLARE
   v_username varchar2(100);
   v_temp integer;
   v_text CLOB := '';
   v_cur_email_id varchar2(1000) := '';
   v_text_tbl clob := '';
BEGIN
select count(*) into v_temp from admin_item where item_id = :new.item_id;
if (v_temp > 1) then -- version
v_text := 'Model ' || :new.item_id || ' was versioned. New version number: ' || :new.ver_nr || '<br>';
v_text := v_text || 'Please verify if you need to update your model mappings: <br> <br> <table> <tr><th>Model Map ID</th><th>Model Map Version</th><th>Model Mapping Name</th><th>Model Mapping Short Name</th> </tr>';

for cur in (select distinct ai.item_id, ai.ver_nr, ai.item_nm, ai.item_long_nm, email_id, e.usr_nm from admin_item ai, nci_mdl_map m, vw_usr_email e  where (src_mdl_item_id = :new.item_id or tgt_mdl_item_id = :new.item_id)
and (ai.creat_usr_id = e.usr_nm or ai.lst_upd_usr_id = e.usr_nm) and e.email_id is not null and ai.item_id = m.item_id and ai.ver_nr = m.ver_nr
and ai.admin_item_typ_id = 58 order by e.email_id) loop
if (v_cur_email_id is null) then v_cur_email_id := cur.email_id; end if;
if cur.email_id = v_cur_email_id then
v_text_tbl :=v_text_tbl ||  '<tr><td>' || cur.item_id || '</td><td>' || cur.ver_nr || '</td><td>' ||cur.item_nm || '</td><td> ' || cur.item_long_nm || '</td></tr>';
else
v_text_tbl := v_text_tbl || '</table>';
begin
nci_api.sendEmail(v_cur_email_id,'Model used in your Model Mapping Versioned',v_text || v_text_tbl);
end;
--raise_application_error(-20000, v_text || v_text_tbl);
v_text_tbl := '';
v_text_tbl := v_text_tbl || '<tr><td>' || cur.item_id || '</td><td>' || cur.ver_nr || '</td><td>' ||cur.item_nm || '</td><td> ' || cur.item_long_nm || '</td></tr>';
v_cur_email_id := cur.email_id;
end if;
end loop;
v_text_tbl := v_text_tbl || '</table>';
--raise_application_error(-20000,v_text || v_text_tbl);
begin
nci_api.sendEmail(v_cur_email_id,'Model used in your Model Mapping Versioned',v_text || v_text_tbl);
--nci_api.sendEmail('deepali.manathara@nih.gov','Test','Validate');
end;
end if;
end;
/


alter table nci_mdr_cntrl add (
	"CREAT_DT" DATE DEFAULT sysdate, 
	"CREAT_USR_ID" VARCHAR2(50 BYTE) COLLATE "USING_NLS_COMP" DEFAULT user, 
	"LST_UPD_USR_ID" VARCHAR2(50 BYTE) COLLATE "USING_NLS_COMP" DEFAULT user, 
	"FLD_DELETE" NUMBER(1,0) DEFAULT 0, 
	"LST_DEL_DT" DATE DEFAULT sysdate, 
	"S2P_TRN_DT" DATE DEFAULT sysdate, 
	"LST_UPD_DT" DATE DEFAULT sysdate);

grant select on nci_mdr_cntrl to onedata_Ra;

Insert into NCI_MDR_CNTRL (ID,PARAM_NM,PARAM_VAL) values (15,'USELLM','1');
commit;

