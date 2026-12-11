DROP POLICY IF EXISTS "Profiles viewable by everyone" ON public.profiles;
CREATE POLICY "Users and admins can view profiles" ON public.profiles
  FOR SELECT TO authenticated
  USING (
    (select auth.uid()) = id
    OR (select public.has_role((select auth.uid()), 'admin'::public.app_role))
  );
REVOKE SELECT ON TABLE public.profiles FROM anon, public;
GRANT SELECT ON TABLE public.profiles TO authenticated, service_role;

CREATE OR REPLACE VIEW public.public_profiles
WITH (security_barrier = true)
AS
SELECT p.id, p.display_name, p.city
FROM public.profiles AS p
WHERE EXISTS (
  SELECT 1
  FROM public.products AS product
  WHERE product.seller_id = p.id
);
GRANT SELECT ON public.public_profiles TO anon, authenticated;
COMMENT ON VIEW public.public_profiles IS 'Public seller name and city only; private contact fields remain on profiles.';

DROP POLICY IF EXISTS "Reviews viewable by everyone" ON public.reviews;
CREATE POLICY "Users can view own reviews" ON public.reviews
  FOR SELECT TO authenticated
  USING ((select auth.uid()) = user_id);
REVOKE SELECT ON TABLE public.reviews FROM anon, public;
GRANT SELECT ON TABLE public.reviews TO authenticated, service_role;

CREATE OR REPLACE VIEW public.public_reviews
WITH (security_barrier = true)
AS
SELECT
  r.id,
  r.product_id,
  r.rating,
  r.comment,
  r.created_at,
  COALESCE(NULLIF(btrim(p.display_name), ''), 'Anonymous') AS display_name
FROM public.reviews AS r
LEFT JOIN public.profiles AS p ON p.id = r.user_id;
GRANT SELECT ON public.public_reviews TO anon, authenticated;
COMMENT ON VIEW public.public_reviews IS 'Public review display fields without reviewer identifiers or private profile fields.';

DROP POLICY IF EXISTS "Anyone can subscribe" ON public.email_subscriptions;
CREATE POLICY "Anyone can subscribe with valid email" ON public.email_subscriptions
  FOR INSERT TO public
  WITH CHECK (
    char_length(btrim(email)) BETWEEN 3 AND 254
    AND btrim(email) ~* '^[[:alnum:]._%+-]+@[[:alnum:].-]+[.][[:alpha:]]{2,}$'
    AND is_active = true
  );

DROP POLICY IF EXISTS "Anyone can insert contact messages" ON public.contact_messages;
CREATE POLICY "Anyone can insert valid contact messages" ON public.contact_messages
  FOR INSERT TO public
  WITH CHECK (
    char_length(btrim(name)) BETWEEN 1 AND 120
    AND char_length(btrim(email)) BETWEEN 3 AND 254
    AND btrim(email) ~* '^[[:alnum:]._%+-]+@[[:alnum:].-]+[.][[:alpha:]]{2,}$'
    AND char_length(btrim(subject)) BETWEEN 1 AND 200
    AND char_length(btrim(message)) BETWEEN 1 AND 5000
    AND is_read = false
  );

DROP POLICY IF EXISTS "Authenticated users can upload product images" ON storage.objects;
CREATE POLICY "Authenticated users can upload product images" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'product-images'
    AND (storage.foldername(name))[1] = (select auth.uid()::text)
  );

DROP POLICY IF EXISTS "Users can update their own product images" ON storage.objects;
CREATE POLICY "Users can update their own product images" ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id = 'product-images'
    AND (storage.foldername(name))[1] = (select auth.uid()::text)
  )
  WITH CHECK (
    bucket_id = 'product-images'
    AND (storage.foldername(name))[1] = (select auth.uid()::text)
  );

DROP POLICY IF EXISTS "Users can delete their own product images" ON storage.objects;
CREATE POLICY "Users can delete their own product images" ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id = 'product-images'
    AND (storage.foldername(name))[1] = (select auth.uid()::text)
  );