--
-- PostgreSQL database dump
--

\restrict UrxXw0i1EHtULQ9frx0sN4PQlKasZ742jttvXR8lyhnXw0W4hv396wIse0ZeoDg

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-12-27 15:18:00

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 5200 (class 0 OID 16469)
-- Dependencies: 220
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (role_id, role_name) FROM stdin;
1	customer
2	operations_staff
3	driver
4	administrator
\.


--
-- TOC entry 5202 (class 0 OID 16479)
-- Dependencies: 222
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (user_id, role_id, full_name, email, password_hash, phone, account_status, created_at) FROM stdin;
2	4	Test Administrator	admin@test.com	$2b$12$mwKkgWfC7LyKT4erQh13DetfzTFgooNBBCtyNqlsOI31goRoGlYb2	0771234567	active	2026-12-22 13:01:40.359382
1	1	Test Customer	testcustomer@example.com	$2b$12$Q8OWuX97aYsavF8qgpUmfet3Vs8hVPtG7TyZ5fCwYzEOmsiaQJlca	0771234567	inactive	2026-12-22 08:37:32.212454
\.


--
-- TOC entry 5204 (class 0 OID 16504)
-- Dependencies: 224
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customers (customer_id, user_id, country_of_residence) FROM stdin;
1	1	Sri Lanka
2	2	Sri Lanka
\.


--
-- TOC entry 5210 (class 0 OID 16555)
-- Dependencies: 230
-- Data for Name: tour_packages; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tour_packages (package_id, package_name, description, duration_days, base_price, is_active) FROM stdin;
1	Cultural Heritage Tour	Explore the cultural and historical attractions of Anuradhapura, Sigiriya and Kandy.	5	95000.00	t
2	Hill Country Escape	Discover the scenic hill country destinations of Kandy, Nuwara Eliya, Haputale and Ella.	6	145000.00	t
3	Southern Coast Adventure	Experience the beautiful southern coastline, beaches and coastal attractions.	5	125000.00	t
4	Wildlife and Nature Tour	Enjoy the natural beauty of Ella, Yala and Mirissa.	4	110000.00	t
\.


--
-- TOC entry 5214 (class 0 OID 16595)
-- Dependencies: 234
-- Data for Name: trip_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.trip_requests (trip_request_id, customer_id, package_id, start_date, end_date, passenger_count, request_status, created_at) FROM stdin;
\.


--
-- TOC entry 5216 (class 0 OID 16622)
-- Dependencies: 236
-- Data for Name: itineraries; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.itineraries (itinerary_id, trip_request_id, previous_itinerary_id, version_number, created_by, created_at, notes) FROM stdin;
\.


--
-- TOC entry 5224 (class 0 OID 16719)
-- Dependencies: 244
-- Data for Name: quotations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.quotations (quotation_id, trip_request_id, itinerary_id, quotation_number, total_amount, issued_at, valid_until, quotation_status) FROM stdin;
\.


--
-- TOC entry 5228 (class 0 OID 16771)
-- Dependencies: 248
-- Data for Name: bookings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.bookings (booking_id, quotation_id, booking_date, booking_status, confirmed_at) FROM stdin;
\.


--
-- TOC entry 5208 (class 0 OID 16540)
-- Dependencies: 228
-- Data for Name: destinations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.destinations (destination_id, destination_name, description, district, latitude, longitude, is_active) FROM stdin;
2	Ella	Popular hill country destination	Badulla	6.866700	81.046600	t
4	Kandy	Cultural city famous for the Temple of the Sacred Tooth Relic.	Kandy	7.290600	80.633700	t
5	Nuwara Eliya	Hill country destination known for tea plantations and cool climate.	Nuwara Eliya	6.949700	80.789100	t
6	Sigiriya	Historic destination famous for the ancient Sigiriya Rock Fortress.	Matale	7.957000	80.760300	t
7	Galle	Coastal city famous for the historic Galle Fort.	Galle	6.053500	80.221000	t
8	Mirissa	Popular beach destination known for whale watching and coastal scenery.	Matara	5.948500	80.471600	t
9	Yala	Wildlife destination famous for Yala National Park.	Hambantota	6.372500	81.518500	t
10	Arugam Bay	Popular surfing destination on the eastern coast of Sri Lanka.	Ampara	6.840600	81.836800	t
11	Anuradhapura	Ancient capital featuring historic Buddhist monuments and ruins.	Anuradhapura	8.311400	80.403700	t
12	Trincomalee	Coastal destination known for beaches and natural harbour.	Trincomalee	8.587400	81.215200	t
13	Bentota	Coastal resort destination known for beaches and water activities.	Galle	6.425900	79.995800	t
14	Haputale	Hill country destination famous for scenic viewpoints and tea estates.	Badulla	6.765400	80.951000	t
15	Hiriketiya	A beautiful coastal destination known for its crescent-shaped beach and surfing.	Matara	5.964700	80.706000	t
\.


--
-- TOC entry 5220 (class 0 OID 16679)
-- Dependencies: 240
-- Data for Name: destination_routes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.destination_routes (route_id, origin_destination_id, destination_destination_id, distance_km, estimated_duration_minutes) FROM stdin;
1	14	2	50.00	100
2	9	2	90.00	180
3	6	2	183.00	330
4	4	2	134.00	270
5	6	4	89.00	150
6	5	4	80.00	210
7	2	4	134.00	270
8	14	5	47.00	90
9	4	5	80.00	210
10	11	6	70.00	120
11	4	6	89.00	150
12	2	6	183.00	330
13	13	7	55.00	105
14	8	7	33.00	60
15	9	8	120.00	180
16	7	8	33.00	60
17	8	9	120.00	180
18	2	9	90.00	180
19	6	11	70.00	120
20	7	13	55.00	105
21	5	14	47.00	90
22	2	14	50.00	100
\.


--
-- TOC entry 5206 (class 0 OID 16519)
-- Dependencies: 226
-- Data for Name: drivers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.drivers (driver_id, user_id, licence_number, licence_expiry_date, availability_status) FROM stdin;
\.


--
-- TOC entry 5218 (class 0 OID 16654)
-- Dependencies: 238
-- Data for Name: itinerary_stops; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.itinerary_stops (itinerary_stop_id, itinerary_id, destination_id, day_number, stop_order, arrival_date, departure_date, notes) FROM stdin;
\.


--
-- TOC entry 5212 (class 0 OID 16570)
-- Dependencies: 232
-- Data for Name: package_destinations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.package_destinations (package_destination_id, package_id, destination_id, stop_order) FROM stdin;
1	1	11	1
2	1	6	2
3	1	4	3
4	2	4	1
5	2	5	2
6	2	14	3
7	2	2	4
8	3	13	1
9	3	7	2
10	3	8	3
11	4	2	1
12	4	9	2
13	4	8	3
\.


--
-- TOC entry 5230 (class 0 OID 16790)
-- Dependencies: 250
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payments (payment_id, booking_id, amount, payment_date, payment_method, payment_status, reference_number) FROM stdin;
\.


--
-- TOC entry 5222 (class 0 OID 16704)
-- Dependencies: 242
-- Data for Name: pricing_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pricing_rules (pricing_rule_id, rule_name, rate_type, rate_amount, effective_from, effective_to, is_active) FROM stdin;
\.


--
-- TOC entry 5226 (class 0 OID 16747)
-- Dependencies: 246
-- Data for Name: quotation_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.quotation_items (quotation_item_id, quotation_id, pricing_rule_id, description, quantity, unit_price, line_total) FROM stdin;
\.


--
-- TOC entry 5232 (class 0 OID 16809)
-- Dependencies: 252
-- Data for Name: vehicles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehicles (vehicle_id, registration_number, vehicle_type, seating_capacity, vehicle_status) FROM stdin;
\.


--
-- TOC entry 5234 (class 0 OID 16824)
-- Dependencies: 254
-- Data for Name: trip_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.trip_assignments (assignment_id, booking_id, driver_id, vehicle_id, assigned_at, assignment_status) FROM stdin;
\.


--
-- TOC entry 5238 (class 0 OID 16877)
-- Dependencies: 258
-- Data for Name: trip_request_destinations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.trip_request_destinations (request_destination_id, trip_request_id, destination_id, stop_order) FROM stdin;
\.


--
-- TOC entry 5236 (class 0 OID 16853)
-- Dependencies: 256
-- Data for Name: trip_updates; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.trip_updates (trip_update_id, assignment_id, updated_by, update_type, update_time, notes) FROM stdin;
\.


--
-- TOC entry 5244 (class 0 OID 0)
-- Dependencies: 247
-- Name: bookings_booking_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.bookings_booking_id_seq', 1, false);


--
-- TOC entry 5245 (class 0 OID 0)
-- Dependencies: 223
-- Name: customers_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customers_customer_id_seq', 2, true);


--
-- TOC entry 5246 (class 0 OID 0)
-- Dependencies: 239
-- Name: destination_routes_route_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.destination_routes_route_id_seq', 22, true);


--
-- TOC entry 5247 (class 0 OID 0)
-- Dependencies: 227
-- Name: destinations_destination_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.destinations_destination_id_seq', 16, true);


--
-- TOC entry 5248 (class 0 OID 0)
-- Dependencies: 225
-- Name: drivers_driver_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.drivers_driver_id_seq', 1, false);


--
-- TOC entry 5249 (class 0 OID 0)
-- Dependencies: 235
-- Name: itineraries_itinerary_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.itineraries_itinerary_id_seq', 1, false);


--
-- TOC entry 5250 (class 0 OID 0)
-- Dependencies: 237
-- Name: itinerary_stops_itinerary_stop_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.itinerary_stops_itinerary_stop_id_seq', 1, false);


--
-- TOC entry 5251 (class 0 OID 0)
-- Dependencies: 231
-- Name: package_destinations_package_destination_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.package_destinations_package_destination_id_seq', 19, true);


--
-- TOC entry 5252 (class 0 OID 0)
-- Dependencies: 249
-- Name: payments_payment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.payments_payment_id_seq', 1, false);


--
-- TOC entry 5253 (class 0 OID 0)
-- Dependencies: 241
-- Name: pricing_rules_pricing_rule_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pricing_rules_pricing_rule_id_seq', 1, false);


--
-- TOC entry 5254 (class 0 OID 0)
-- Dependencies: 245
-- Name: quotation_items_quotation_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.quotation_items_quotation_item_id_seq', 1, false);


--
-- TOC entry 5255 (class 0 OID 0)
-- Dependencies: 243
-- Name: quotations_quotation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.quotations_quotation_id_seq', 1, false);


--
-- TOC entry 5256 (class 0 OID 0)
-- Dependencies: 219
-- Name: roles_role_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_role_id_seq', 4, true);


--
-- TOC entry 5257 (class 0 OID 0)
-- Dependencies: 229
-- Name: tour_packages_package_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tour_packages_package_id_seq', 6, true);


--
-- TOC entry 5258 (class 0 OID 0)
-- Dependencies: 253
-- Name: trip_assignments_assignment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.trip_assignments_assignment_id_seq', 1, false);


--
-- TOC entry 5259 (class 0 OID 0)
-- Dependencies: 257
-- Name: trip_request_destinations_request_destination_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.trip_request_destinations_request_destination_id_seq', 1, false);


--
-- TOC entry 5260 (class 0 OID 0)
-- Dependencies: 233
-- Name: trip_requests_trip_request_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.trip_requests_trip_request_id_seq', 1, false);


--
-- TOC entry 5261 (class 0 OID 0)
-- Dependencies: 255
-- Name: trip_updates_trip_update_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.trip_updates_trip_update_id_seq', 1, false);


--
-- TOC entry 5262 (class 0 OID 0)
-- Dependencies: 221
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_user_id_seq', 2, true);


--
-- TOC entry 5263 (class 0 OID 0)
-- Dependencies: 251
-- Name: vehicles_vehicle_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vehicles_vehicle_id_seq', 1, false);


-- Completed on 2026-12-27 15:18:01

--
-- PostgreSQL database dump complete
--

\unrestrict UrxXw0i1EHtULQ9frx0sN4PQlKasZ742jttvXR8lyhnXw0W4hv396wIse0ZeoDg

