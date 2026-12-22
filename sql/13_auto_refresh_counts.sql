-- SOS Phones : keep the distress counts current by themselves.  Safe to re-run.
--
-- The chips read distress_vocab, a cached view, because counting live is too
-- slow for a page load. pg_cron now refreshes it every 15 minutes inside the
-- database, so nobody has to run refresh_distress_vocab() by hand. The refresh
-- is CONCURRENTLY, so the page keeps working while it runs.
--
-- Check on it:  select status, start_time, return_message
--               from cron.job_run_details order by start_time desc limit 5;
-- Stop it:      select cron.unschedule('refresh-distress-counts');
create extension if not exists pg_cron;

-- scheduling under the same name replaces the existing job
select cron.schedule('refresh-distress-counts', '*/15 * * * *',
                     'select public.refresh_distress_vocab()');

-- the job log is never trimmed by itself
select cron.schedule('trim-cron-log', '20 4 * * *',
                     $$delete from cron.job_run_details where end_time < now() - interval '14 days'$$);
