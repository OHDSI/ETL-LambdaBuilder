


with verbatim_placeholders as (
	select drug_concept_id, count(person_id) as record_count, 
		sum(case when days_supply between 1 and 365 then 1 else 0 end) as records_w_days_supply, int(avg(case when days_supply between 1 and 365 then days_supply else NULL end)) as avg_days_supply, 
		sum(case when quantity between 1 and 365 then 1 else 0 end) as records_w_quantity, int(avg(case when quantity between 1 and 365 then quantity else NULL end)) as avg_quantity
	from optum_ehr.cdm_optum_ehr_v4154.drug_exposure
	group by drug_concept_id
),

ingredient_placeholders as (
	select c1.concept_id, count(person_id) as ing_record_count, 
		sum(case when days_supply between 1 and 365 then 1 else 0 end) as records_w_ing_days_supply, int(avg(case when days_supply between 1 and 365 then days_supply else NULL end)) as avg_ing_days_supply, 
		sum(case when quantity between 1 and 365 then 1 else 0 end) as records_w_ing_quantity, int(avg(case when quantity between 1 and 365 then quantity else NULL end)) as avg_ing_quantity
	from optum_ehr.cdm_optum_ehr_v4154.drug_exposure de1
		inner join optum_ehr.cdm_optum_ehr_v4154.concept_ancestor ca1
		on de1.drug_concept_id = ca1.descendant_concept_id
		inner join optum_ehr.cdm_optum_ehr_v4154.concept c1
		on ca1.ancestor_concept_id = c1.concept_id
		and c1.concept_class_id = 'Ingredient'
	group by c1.concept_id
),
dod_placeholders as (
	select drug_concept_id, count(person_id) as record_count, 
		sum(case when days_supply between 1 and 365 then 1 else 0 end) as records_w_days_supply, int(avg(case when days_supply between 1 and 365 then days_supply else NULL end)) as avg_days_supply, 
		sum(case when quantity between 1 and 365 then 1 else 0 end) as records_w_quantity, int(avg(case when quantity between 1 and 365 then quantity else NULL end)) as avg_quantity
	from optum_extended_dod.cdm_optum_extended_dod_v4155.drug_exposure
	group by drug_concept_id
),

placeholders as (
	select vp1.drug_concept_id, vp1.record_count, vp1.records_w_days_supply, vp1.avg_days_supply, vp1.records_w_quantity, vp1.avg_quantity,
		max(ip1.ing_record_count) as ing_record_count, max(ip1.records_w_ing_days_supply) as records_w_ing_days_supply, max(ip1.avg_ing_days_supply) as avg_ing_days_supply, 
		max(ip1.records_w_ing_quantity) as records_w_ing_quantity, max(ip1.avg_ing_quantity) as avg_ing_quantity,
		max(dp1.record_count) as dod_record_count, max(dp1.records_w_days_supply) as dod_records_w_days_supply, max(dp1.avg_days_supply) as dod_avg_days_supply
	
	from verbatim_placeholders vp1
		inner join optum_ehr.cdm_optum_ehr_v4154.concept_ancestor ca1
		on vp1.drug_concept_id = ca1.descendant_concept_id
		inner join ingredient_placeholders ip1
		on ca1.ancestor_concept_id = ip1.concept_id
		left join dod_placeholders dp1
		on vp1.drug_concept_id = dp1.drug_concept_id
		group by vp1.drug_concept_id, vp1.record_count, vp1.records_w_days_supply, vp1.avg_days_supply, vp1.records_w_quantity, vp1.avg_quantity
)


select de1.drug_exposure_id, de1.person_id, de1.drug_concept_id, de1.drug_exposure_start_date,
	CASE WHEN de1.days_supply > 0 AND de1.days_supply <= 365 then dateadd(day, de1.days_supply, de1.drug_exposure_start_date)
		WHEN p1.records_w_days_supply >= 10 and p1.avg_days_supply > 0 and p1.avg_days_supply <= 365 then dateadd(day, p1.avg_days_supply, de1.drug_exposure_start_date)
		WHEN p1.records_w_ing_days_supply >= 10 and p1.avg_ing_days_supply > 0 and p1.avg_ing_days_supply <= 365 then dateadd(day, p1.avg_ing_days_supply, de1.drug_exposure_start_date)
		WHEN p1.dod_records_w_days_supply >= 10 and p1.dod_avg_days_supply > 0 and p1.dod_avg_days_supply <= 365 then dateadd(day, p1.dod_avg_days_supply, de1.drug_exposure_start_date)
		WHEN de1.quantity > 0 AND de1.quantity <= 365 then dateadd(day, de1.quantity, de1.drug_exposure_start_date)
		WHEN p1.records_w_quantity >= 10 and p1.avg_quantity > 0 and p1.avg_quantity <= 365 then dateadd(day, p1.avg_quantity, de1.drug_exposure_start_date)
		WHEN p1.records_w_ing_quantity >= 10 and p1.avg_ing_quantity > 0 and p1.avg_ing_quantity <= 365 then dateadd(day, p1.avg_ing_quantity, de1.drug_exposure_start_date)
		ELSE drug_exposure_start_date  --set end to start if no person-level data and no placeholder available
	END as drug_exposure_end_date,  /*****the only field that we're updating *****/
	de1.verbatim_end_date, de1.drug_type_concept_id, de1.stop_reason, de1.refills, de1.quantity, de1.days_supply, de1.sig, de1.route_concept_id, de1.lot_number, de1.provider_id, de1.visit_occurrence_id, de1.visit_detail_id, de1.drug_source_value, de1.drug_source_concept_id, de1.route_source_value, de1.dose_unit_source_value
from 
(select * from optum_ehr.cdm_optum_ehr_v4154.drug_exposure limit 1000) de1
left join placeholders p1
on de1.drug_concept_id = p1.drug_concept_id
;









