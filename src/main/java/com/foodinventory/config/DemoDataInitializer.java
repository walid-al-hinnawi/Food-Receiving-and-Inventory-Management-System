package com.foodinventory.config;

import com.foodinventory.demo.DemoDataSeeder;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.ApplicationListener;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

@Component
@Profile("demo")
@ConditionalOnProperty(name = "app.demo-data.enabled", havingValue = "true")
public class DemoDataInitializer implements ApplicationListener<ApplicationReadyEvent> {

	private final DemoDataSeeder demoDataSeeder;

	public DemoDataInitializer(DemoDataSeeder demoDataSeeder) {
		this.demoDataSeeder = demoDataSeeder;
	}

	@Override
	public void onApplicationEvent(ApplicationReadyEvent event) {
		demoDataSeeder.seedIfEmpty();
	}
}
