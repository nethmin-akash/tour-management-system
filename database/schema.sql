--
-- PostgreSQL database dump
--

\restrict PpEZUg1A3LJ2TkeewyJr08haa7fZe8dIwVp6nSugNHQN3wK8YZTE6uD9XZ0QcN4

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: bookings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bookings (
    booking_id integer NOT NULL,
    quotation_id integer NOT NULL,
    booking_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    booking_status character varying(30) DEFAULT 'confirmed'::character varying NOT NULL,
    confirmed_at timestamp without time zone
);


--
-- Name: bookings_booking_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.bookings ALTER COLUMN booking_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.bookings_booking_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: currency_exchange_rates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.currency_exchange_rates (
    currency_rate_id integer NOT NULL,
    currency_code character varying(3) NOT NULL,
    usd_to_currency_rate numeric(12,6) NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_by integer,
    CONSTRAINT chk_currency_code CHECK (((currency_code)::text = 'EUR'::text)),
    CONSTRAINT chk_exchange_rate CHECK ((usd_to_currency_rate > (0)::numeric))
);


--
-- Name: currency_exchange_rates_currency_rate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.currency_exchange_rates ALTER COLUMN currency_rate_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.currency_exchange_rates_currency_rate_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    customer_id integer NOT NULL,
    user_id integer NOT NULL,
    country_of_residence character varying(100)
);


--
-- Name: customers_customer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.customers ALTER COLUMN customer_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.customers_customer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: destination_routes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.destination_routes (
    route_id integer NOT NULL,
    origin_destination_id integer NOT NULL,
    destination_destination_id integer NOT NULL,
    distance_km numeric(8,2) NOT NULL,
    estimated_duration_minutes integer,
    CONSTRAINT chk_different_destinations CHECK ((origin_destination_id <> destination_destination_id)),
    CONSTRAINT chk_route_distance CHECK ((distance_km > (0)::numeric)),
    CONSTRAINT chk_route_duration CHECK (((estimated_duration_minutes IS NULL) OR (estimated_duration_minutes > 0)))
);


--
-- Name: destination_routes_route_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.destination_routes ALTER COLUMN route_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.destination_routes_route_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: destinations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.destinations (
    destination_id integer NOT NULL,
    destination_name character varying(150) NOT NULL,
    description text,
    district character varying(100),
    latitude numeric(9,6),
    longitude numeric(9,6),
    is_active boolean DEFAULT true NOT NULL
);


--
-- Name: destinations_destination_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.destinations ALTER COLUMN destination_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.destinations_destination_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: drivers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.drivers (
    driver_id integer NOT NULL,
    user_id integer NOT NULL,
    licence_number character varying(50) NOT NULL,
    licence_expiry_date date,
    availability_status character varying(20) DEFAULT 'available'::character varying NOT NULL,
    CONSTRAINT chk_driver_availability CHECK (((availability_status)::text = ANY ((ARRAY['available'::character varying, 'unavailable'::character varying, 'on_trip'::character varying])::text[])))
);


--
-- Name: drivers_driver_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.drivers ALTER COLUMN driver_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.drivers_driver_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: itineraries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.itineraries (
    itinerary_id integer NOT NULL,
    trip_request_id integer NOT NULL,
    previous_itinerary_id integer,
    version_number integer NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    notes text,
    CONSTRAINT chk_itinerary_version CHECK ((version_number > 0))
);


--
-- Name: itineraries_itinerary_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.itineraries ALTER COLUMN itinerary_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.itineraries_itinerary_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: itinerary_stops; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.itinerary_stops (
    itinerary_stop_id integer NOT NULL,
    itinerary_id integer NOT NULL,
    destination_id integer NOT NULL,
    day_number integer NOT NULL,
    stop_order integer NOT NULL,
    arrival_date date,
    departure_date date,
    notes text,
    CONSTRAINT chk_itinerary_day CHECK ((day_number > 0)),
    CONSTRAINT chk_itinerary_stop_order CHECK ((stop_order > 0))
);


--
-- Name: itinerary_stops_itinerary_stop_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.itinerary_stops ALTER COLUMN itinerary_stop_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.itinerary_stops_itinerary_stop_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: package_destinations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.package_destinations (
    package_destination_id integer NOT NULL,
    package_id integer NOT NULL,
    destination_id integer NOT NULL,
    stop_order integer NOT NULL,
    CONSTRAINT chk_stop_order CHECK ((stop_order > 0))
);


--
-- Name: package_destinations_package_destination_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.package_destinations ALTER COLUMN package_destination_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.package_destinations_package_destination_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    payment_id integer NOT NULL,
    booking_id integer NOT NULL,
    amount numeric(12,2) NOT NULL,
    payment_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    payment_method character varying(30),
    payment_status character varying(30) DEFAULT 'pending'::character varying NOT NULL,
    reference_number character varying(100),
    CONSTRAINT chk_payment_amount CHECK ((amount > (0)::numeric))
);


--
-- Name: payments_payment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.payments ALTER COLUMN payment_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.payments_payment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pricing_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pricing_rules (
    pricing_rule_id integer NOT NULL,
    rule_name character varying(100) NOT NULL,
    rate_type character varying(30) NOT NULL,
    rate_amount numeric(12,2) NOT NULL,
    effective_from date,
    effective_to date,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT chk_pricing_dates CHECK (((effective_to IS NULL) OR (effective_from IS NULL) OR (effective_to >= effective_from))),
    CONSTRAINT chk_pricing_rate_type CHECK (((rate_type)::text = ANY ((ARRAY['per_km'::character varying, 'daily_vehicle'::character varying, 'fixed'::character varying])::text[]))),
    CONSTRAINT chk_rate_amount CHECK ((rate_amount >= (0)::numeric))
);


--
-- Name: pricing_rules_pricing_rule_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pricing_rules ALTER COLUMN pricing_rule_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pricing_rules_pricing_rule_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: quotation_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quotation_items (
    quotation_item_id integer NOT NULL,
    quotation_id integer NOT NULL,
    pricing_rule_id integer,
    description character varying(255) NOT NULL,
    quantity numeric(10,2) NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    line_total numeric(12,2) NOT NULL,
    CONSTRAINT chk_quotation_item_prices CHECK (((unit_price >= (0)::numeric) AND (line_total >= (0)::numeric))),
    CONSTRAINT chk_quotation_item_quantity CHECK ((quantity > (0)::numeric))
);


--
-- Name: quotation_items_quotation_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.quotation_items ALTER COLUMN quotation_item_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.quotation_items_quotation_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: quotations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quotations (
    quotation_id integer NOT NULL,
    trip_request_id integer NOT NULL,
    itinerary_id integer NOT NULL,
    quotation_number character varying(50) NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    issued_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    valid_until date,
    quotation_status character varying(30) DEFAULT 'draft'::character varying NOT NULL,
    CONSTRAINT chk_quotation_amount CHECK ((total_amount >= (0)::numeric))
);


--
-- Name: quotations_quotation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.quotations ALTER COLUMN quotation_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.quotations_quotation_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    role_id integer NOT NULL,
    role_name character varying(50) NOT NULL
);


--
-- Name: roles_role_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.roles ALTER COLUMN role_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.roles_role_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tour_packages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tour_packages (
    package_id integer NOT NULL,
    package_name character varying(150) NOT NULL,
    description text,
    duration_days integer NOT NULL,
    base_price numeric(12,2),
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT chk_package_duration CHECK ((duration_days > 0)),
    CONSTRAINT chk_package_price CHECK (((base_price IS NULL) OR (base_price >= (0)::numeric)))
);


--
-- Name: tour_packages_package_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tour_packages ALTER COLUMN package_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tour_packages_package_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: trip_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trip_assignments (
    assignment_id integer NOT NULL,
    booking_id integer NOT NULL,
    driver_id integer NOT NULL,
    vehicle_id integer NOT NULL,
    assigned_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    assignment_status character varying(30) DEFAULT 'assigned'::character varying NOT NULL
);


--
-- Name: trip_assignments_assignment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trip_assignments ALTER COLUMN assignment_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.trip_assignments_assignment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: trip_request_destinations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trip_request_destinations (
    request_destination_id integer NOT NULL,
    trip_request_id integer NOT NULL,
    destination_id integer NOT NULL,
    stop_order integer NOT NULL,
    CONSTRAINT chk_request_stop_order CHECK ((stop_order > 0))
);


--
-- Name: trip_request_destinations_request_destination_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trip_request_destinations ALTER COLUMN request_destination_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.trip_request_destinations_request_destination_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: trip_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trip_requests (
    trip_request_id integer NOT NULL,
    customer_id integer NOT NULL,
    package_id integer,
    start_date date NOT NULL,
    end_date date NOT NULL,
    passenger_count integer NOT NULL,
    request_status character varying(30) DEFAULT 'pending'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    customer_notes text,
    CONSTRAINT chk_passenger_count CHECK ((passenger_count > 0)),
    CONSTRAINT chk_trip_dates CHECK ((end_date >= start_date))
);


--
-- Name: trip_requests_trip_request_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trip_requests ALTER COLUMN trip_request_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.trip_requests_trip_request_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: trip_updates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trip_updates (
    trip_update_id integer NOT NULL,
    assignment_id integer NOT NULL,
    updated_by integer NOT NULL,
    update_type character varying(50) NOT NULL,
    update_time timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    notes text
);


--
-- Name: trip_updates_trip_update_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trip_updates ALTER COLUMN trip_update_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.trip_updates_trip_update_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    role_id integer NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    password_hash text NOT NULL,
    phone character varying(20),
    account_status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    preferred_currency character varying(3) DEFAULT 'USD'::character varying NOT NULL,
    CONSTRAINT chk_account_status CHECK (((account_status)::text = ANY ((ARRAY['active'::character varying, 'inactive'::character varying, 'suspended'::character varying])::text[]))),
    CONSTRAINT chk_user_preferred_currency CHECK (((preferred_currency)::text = ANY ((ARRAY['USD'::character varying, 'EUR'::character varying])::text[])))
);


--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.users ALTER COLUMN user_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vehicles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vehicles (
    vehicle_id integer NOT NULL,
    registration_number character varying(30) NOT NULL,
    vehicle_type character varying(50) NOT NULL,
    seating_capacity integer NOT NULL,
    vehicle_status character varying(30) DEFAULT 'available'::character varying NOT NULL,
    CONSTRAINT chk_vehicle_capacity CHECK ((seating_capacity > 0))
);


--
-- Name: vehicles_vehicle_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.vehicles ALTER COLUMN vehicle_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.vehicles_vehicle_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: bookings bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_pkey PRIMARY KEY (booking_id);


--
-- Name: bookings bookings_quotation_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_quotation_id_key UNIQUE (quotation_id);


--
-- Name: currency_exchange_rates currency_exchange_rates_currency_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency_exchange_rates
    ADD CONSTRAINT currency_exchange_rates_currency_code_key UNIQUE (currency_code);


--
-- Name: currency_exchange_rates currency_exchange_rates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency_exchange_rates
    ADD CONSTRAINT currency_exchange_rates_pkey PRIMARY KEY (currency_rate_id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- Name: customers customers_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_user_id_key UNIQUE (user_id);


--
-- Name: destination_routes destination_routes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_routes
    ADD CONSTRAINT destination_routes_pkey PRIMARY KEY (route_id);


--
-- Name: destinations destinations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destinations
    ADD CONSTRAINT destinations_pkey PRIMARY KEY (destination_id);


--
-- Name: drivers drivers_licence_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_licence_number_key UNIQUE (licence_number);


--
-- Name: drivers drivers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_pkey PRIMARY KEY (driver_id);


--
-- Name: drivers drivers_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_user_id_key UNIQUE (user_id);


--
-- Name: itineraries itineraries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itineraries
    ADD CONSTRAINT itineraries_pkey PRIMARY KEY (itinerary_id);


--
-- Name: itinerary_stops itinerary_stops_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itinerary_stops
    ADD CONSTRAINT itinerary_stops_pkey PRIMARY KEY (itinerary_stop_id);


--
-- Name: package_destinations package_destinations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.package_destinations
    ADD CONSTRAINT package_destinations_pkey PRIMARY KEY (package_destination_id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (payment_id);


--
-- Name: pricing_rules pricing_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pricing_rules
    ADD CONSTRAINT pricing_rules_pkey PRIMARY KEY (pricing_rule_id);


--
-- Name: quotation_items quotation_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotation_items
    ADD CONSTRAINT quotation_items_pkey PRIMARY KEY (quotation_item_id);


--
-- Name: quotations quotations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotations
    ADD CONSTRAINT quotations_pkey PRIMARY KEY (quotation_id);


--
-- Name: quotations quotations_quotation_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotations
    ADD CONSTRAINT quotations_quotation_number_key UNIQUE (quotation_number);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (role_id);


--
-- Name: roles roles_role_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_role_name_key UNIQUE (role_name);


--
-- Name: tour_packages tour_packages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tour_packages
    ADD CONSTRAINT tour_packages_pkey PRIMARY KEY (package_id);


--
-- Name: trip_assignments trip_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_assignments
    ADD CONSTRAINT trip_assignments_pkey PRIMARY KEY (assignment_id);


--
-- Name: trip_request_destinations trip_request_destinations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_request_destinations
    ADD CONSTRAINT trip_request_destinations_pkey PRIMARY KEY (request_destination_id);


--
-- Name: trip_requests trip_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_requests
    ADD CONSTRAINT trip_requests_pkey PRIMARY KEY (trip_request_id);


--
-- Name: trip_updates trip_updates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_updates
    ADD CONSTRAINT trip_updates_pkey PRIMARY KEY (trip_update_id);


--
-- Name: destinations uq_destination_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destinations
    ADD CONSTRAINT uq_destination_name UNIQUE (destination_name);


--
-- Name: destination_routes uq_destination_route; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_routes
    ADD CONSTRAINT uq_destination_route UNIQUE (origin_destination_id, destination_destination_id);


--
-- Name: itineraries uq_itinerary_request; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itineraries
    ADD CONSTRAINT uq_itinerary_request UNIQUE (itinerary_id, trip_request_id);


--
-- Name: itinerary_stops uq_itinerary_stop_position; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itinerary_stops
    ADD CONSTRAINT uq_itinerary_stop_position UNIQUE (itinerary_id, day_number, stop_order);


--
-- Name: itineraries uq_itinerary_version; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itineraries
    ADD CONSTRAINT uq_itinerary_version UNIQUE (trip_request_id, version_number);


--
-- Name: package_destinations uq_package_destination; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.package_destinations
    ADD CONSTRAINT uq_package_destination UNIQUE (package_id, destination_id);


--
-- Name: package_destinations uq_package_stop_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.package_destinations
    ADD CONSTRAINT uq_package_stop_order UNIQUE (package_id, stop_order);


--
-- Name: trip_request_destinations uq_request_destination; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_request_destinations
    ADD CONSTRAINT uq_request_destination UNIQUE (trip_request_id, destination_id);


--
-- Name: trip_request_destinations uq_request_stop_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_request_destinations
    ADD CONSTRAINT uq_request_stop_order UNIQUE (trip_request_id, stop_order);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: vehicles vehicles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_pkey PRIMARY KEY (vehicle_id);


--
-- Name: vehicles vehicles_registration_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_registration_number_key UNIQUE (registration_number);


--
-- Name: uq_payment_reference; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_payment_reference ON public.payments USING btree (reference_number) WHERE (reference_number IS NOT NULL);


--
-- Name: trip_assignments fk_assignments_bookings; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_assignments
    ADD CONSTRAINT fk_assignments_bookings FOREIGN KEY (booking_id) REFERENCES public.bookings(booking_id);


--
-- Name: trip_assignments fk_assignments_drivers; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_assignments
    ADD CONSTRAINT fk_assignments_drivers FOREIGN KEY (driver_id) REFERENCES public.drivers(driver_id);


--
-- Name: trip_assignments fk_assignments_vehicles; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_assignments
    ADD CONSTRAINT fk_assignments_vehicles FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(vehicle_id);


--
-- Name: bookings fk_bookings_quotations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT fk_bookings_quotations FOREIGN KEY (quotation_id) REFERENCES public.quotations(quotation_id);


--
-- Name: currency_exchange_rates fk_currency_rate_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.currency_exchange_rates
    ADD CONSTRAINT fk_currency_rate_user FOREIGN KEY (updated_by) REFERENCES public.users(user_id);


--
-- Name: customers fk_customers_users; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT fk_customers_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: drivers fk_drivers_users; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT fk_drivers_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- Name: itineraries fk_itineraries_previous; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itineraries
    ADD CONSTRAINT fk_itineraries_previous FOREIGN KEY (previous_itinerary_id) REFERENCES public.itineraries(itinerary_id);


--
-- Name: itineraries fk_itineraries_trip_requests; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itineraries
    ADD CONSTRAINT fk_itineraries_trip_requests FOREIGN KEY (trip_request_id) REFERENCES public.trip_requests(trip_request_id);


--
-- Name: itineraries fk_itineraries_users; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itineraries
    ADD CONSTRAINT fk_itineraries_users FOREIGN KEY (created_by) REFERENCES public.users(user_id);


--
-- Name: itinerary_stops fk_itinerary_stops_destinations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itinerary_stops
    ADD CONSTRAINT fk_itinerary_stops_destinations FOREIGN KEY (destination_id) REFERENCES public.destinations(destination_id);


--
-- Name: itinerary_stops fk_itinerary_stops_itineraries; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itinerary_stops
    ADD CONSTRAINT fk_itinerary_stops_itineraries FOREIGN KEY (itinerary_id) REFERENCES public.itineraries(itinerary_id);


--
-- Name: package_destinations fk_package_destinations_destinations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.package_destinations
    ADD CONSTRAINT fk_package_destinations_destinations FOREIGN KEY (destination_id) REFERENCES public.destinations(destination_id);


--
-- Name: package_destinations fk_package_destinations_packages; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.package_destinations
    ADD CONSTRAINT fk_package_destinations_packages FOREIGN KEY (package_id) REFERENCES public.tour_packages(package_id);


--
-- Name: payments fk_payments_bookings; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT fk_payments_bookings FOREIGN KEY (booking_id) REFERENCES public.bookings(booking_id);


--
-- Name: quotation_items fk_quotation_items_pricing_rules; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotation_items
    ADD CONSTRAINT fk_quotation_items_pricing_rules FOREIGN KEY (pricing_rule_id) REFERENCES public.pricing_rules(pricing_rule_id);


--
-- Name: quotation_items fk_quotation_items_quotations; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotation_items
    ADD CONSTRAINT fk_quotation_items_quotations FOREIGN KEY (quotation_id) REFERENCES public.quotations(quotation_id);


--
-- Name: quotations fk_quotation_matching_itinerary; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotations
    ADD CONSTRAINT fk_quotation_matching_itinerary FOREIGN KEY (itinerary_id, trip_request_id) REFERENCES public.itineraries(itinerary_id, trip_request_id);


--
-- Name: quotations fk_quotations_itineraries; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotations
    ADD CONSTRAINT fk_quotations_itineraries FOREIGN KEY (itinerary_id) REFERENCES public.itineraries(itinerary_id);


--
-- Name: quotations fk_quotations_trip_requests; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quotations
    ADD CONSTRAINT fk_quotations_trip_requests FOREIGN KEY (trip_request_id) REFERENCES public.trip_requests(trip_request_id);


--
-- Name: trip_request_destinations fk_request_destinations_destination; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_request_destinations
    ADD CONSTRAINT fk_request_destinations_destination FOREIGN KEY (destination_id) REFERENCES public.destinations(destination_id);


--
-- Name: trip_request_destinations fk_request_destinations_request; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_request_destinations
    ADD CONSTRAINT fk_request_destinations_request FOREIGN KEY (trip_request_id) REFERENCES public.trip_requests(trip_request_id);


--
-- Name: destination_routes fk_routes_destination; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_routes
    ADD CONSTRAINT fk_routes_destination FOREIGN KEY (destination_destination_id) REFERENCES public.destinations(destination_id);


--
-- Name: destination_routes fk_routes_origin; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_routes
    ADD CONSTRAINT fk_routes_origin FOREIGN KEY (origin_destination_id) REFERENCES public.destinations(destination_id);


--
-- Name: trip_requests fk_trip_requests_customers; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_requests
    ADD CONSTRAINT fk_trip_requests_customers FOREIGN KEY (customer_id) REFERENCES public.customers(customer_id);


--
-- Name: trip_requests fk_trip_requests_packages; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_requests
    ADD CONSTRAINT fk_trip_requests_packages FOREIGN KEY (package_id) REFERENCES public.tour_packages(package_id);


--
-- Name: trip_updates fk_trip_updates_assignments; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_updates
    ADD CONSTRAINT fk_trip_updates_assignments FOREIGN KEY (assignment_id) REFERENCES public.trip_assignments(assignment_id);


--
-- Name: trip_updates fk_trip_updates_users; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_updates
    ADD CONSTRAINT fk_trip_updates_users FOREIGN KEY (updated_by) REFERENCES public.users(user_id);


--
-- Name: users fk_users_roles; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_roles FOREIGN KEY (role_id) REFERENCES public.roles(role_id);


--
-- PostgreSQL database dump complete
--

\unrestrict PpEZUg1A3LJ2TkeewyJr08haa7fZe8dIwVp6nSugNHQN3wK8YZTE6uD9XZ0QcN4

